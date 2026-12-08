// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/access/Ownable2Step.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/IERC20Permit.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

interface IEntryPoint {
    function depositTo(address account) external payable;
    function withdrawTo(address payable withdrawAddress, uint256 withdrawAmount) external;
    function getNonce(address sender, uint192 key) external view returns (uint256 nonce);
    function balanceOf(address account) external view returns (uint256);
}

struct UserOperation {
    address sender;
    uint256 nonce;
    bytes initCode;
    bytes callData;
    uint256 callGasLimit;
    uint256 verificationGasLimit;
    uint256 preVerificationGas;
    uint256 maxFeePerGas;
    uint256 maxPriorityFeePerGas;
    bytes paymasterAndData;
    bytes signature;
}

contract TNUSDPaymasterV2 is Ownable2Step, ReentrancyGuard {
    using SafeERC20 for IERC20;

    uint256 public constant BPS_DENOMINATOR = 10_000;
    uint256 public constant MAX_MARKUP_BPS = 2_500; // Hasta 25% de margen de seguridad

    IEntryPoint public immutable entryPoint;
    address public immutable tnusdToken;

    // Cuánto TNUSD (en unidades de 6 decimales, 1e6 = 1 TNUSD) equivale a 1 token nativo completo (1e18 wei).
    // Ejemplo: si 1 BNB/ETH vale $500 USD, setExchangeRate(500 * 1e6) => 500_000_000.
    uint256 public tnusdPerNativeToken;

    // Recargo porcentual en puntos básicos (ej. 500 = 5%) para absorber volatilidad del token nativo.
    uint256 public markupBps;

    // Pausa de emergencia del patrocinio del paymaster
    bool public paused;

    event GasPaidInTNUSD(address indexed user, uint256 tnusdAmount, uint256 nativeGasCost, uint8 mode);
    event ExchangeRateUpdated(uint256 newRate);
    event MarkupUpdated(uint256 newMarkupBps);
    event PausedStateChanged(bool isPaused);
    event NativeDeposited(uint256 amount);
    event NativeWithdrawn(address indexed to, uint256 amount);
    event TokensWithdrawn(address indexed token, address indexed to, uint256 amount);

    error InvalidAddress();
    error InvalidValue();
    error PaymasterPaused();
    error OnlyEntryPoint();
    error InvalidPaymasterData();
    error WrongPaymasterAddress();
    error InsufficientTNUSDBalance(uint256 required, uint256 available);
    error InsufficientTNUSDAllowance(uint256 required, uint256 available);
    error PermitFailed();

    constructor(address _entryPoint, address _tnusdToken, address _owner)
        Ownable(_owner)
    {
        if (_entryPoint == address(0) || _tnusdToken == address(0) || _owner == address(0)) {
            revert InvalidAddress();
        }
        entryPoint = IEntryPoint(_entryPoint);
        tnusdToken = _tnusdToken;
        tnusdPerNativeToken = 1e6; // Valor inicial de respaldo (1 TNUSD por 1 token nativo) hasta fijar precio real
        markupBps = 500; // 5% de margen por defecto
    }

    function setExchangeRate(uint256 _newRate) external onlyOwner {
        if (_newRate == 0) revert InvalidValue();
        tnusdPerNativeToken = _newRate;
        emit ExchangeRateUpdated(_newRate);
    }

    function setMarkupBps(uint256 _newMarkupBps) external onlyOwner {
        if (_newMarkupBps > MAX_MARKUP_BPS) revert InvalidValue();
        markupBps = _newMarkupBps;
        emit MarkupUpdated(_newMarkupBps);
    }

    function setPaused(bool _paused) external onlyOwner {
        paused = _paused;
        emit PausedStateChanged(_paused);
    }

    function deposit() external payable onlyOwner {
        if (msg.value == 0) revert InvalidValue();
        entryPoint.depositTo{value: msg.value}(address(this));
        emit NativeDeposited(msg.value);
    }

    function entryPointDeposit() external view returns (uint256) {
        return entryPoint.balanceOf(address(this));
    }

    function withdrawTo(address payable withdrawAddress, uint256 amount) external onlyOwner {
        if (withdrawAddress == address(0)) revert InvalidAddress();
        if (amount == 0) revert InvalidValue();
        entryPoint.withdrawTo(withdrawAddress, amount);
        emit NativeWithdrawn(withdrawAddress, amount);
    }

    function getTNUSDAmountForNative(uint256 nativeWeiAmount) public view returns (uint256) {
        uint256 baseAmount = (nativeWeiAmount * tnusdPerNativeToken) / 1e18;
        if (markupBps == 0 || baseAmount == 0) {
            return baseAmount;
        }
        return (baseAmount * (BPS_DENOMINATOR + markupBps)) / BPS_DENOMINATOR;
    }

    /// @dev Si paymasterAndData tiene exactamente 20 bytes, solo valida dirección del paymaster.
    /// Si tiene 20 + 224 = 244 bytes, decodifica (uint256 value, uint256 deadline, uint8 v, bytes32 r, bytes32 s)
    /// para ejecutar IERC20Permit.permit en postOp si hace falta.
    function validatePaymasterUserOp(
        UserOperation calldata userOp,
        bytes32 /* userOpHash */,
        uint256 maxCost
    ) external view returns (bytes memory context, uint256 validationData) {
        if (msg.sender != address(entryPoint)) revert OnlyEntryPoint();
        if (paused) revert PaymasterPaused();
        if (userOp.paymasterAndData.length < 20) revert InvalidPaymasterData();
        if (address(bytes20(userOp.paymasterAndData[:20])) != address(this)) {
            revert WrongPaymasterAddress();
        }

        uint256 tnusdAmountRequired = getTNUSDAmountForNative(maxCost);
        uint256 userBalance = IERC20(tnusdToken).balanceOf(userOp.sender);
        if (userBalance < tnusdAmountRequired) {
            revert InsufficientTNUSDBalance(tnusdAmountRequired, userBalance);
        }

        bytes memory permitPayload = "";
        if (userOp.paymasterAndData.length > 20) {
            if (userOp.paymasterAndData.length != 244) revert InvalidPaymasterData();
            permitPayload = userOp.paymasterAndData[20:];
        } else {
            uint256 currentAllowance = IERC20(tnusdToken).allowance(userOp.sender, address(this));
            if (currentAllowance < tnusdAmountRequired) {
                revert InsufficientTNUSDAllowance(tnusdAmountRequired, currentAllowance);
            }
        }

        context = abi.encode(userOp.sender, tnusdAmountRequired, permitPayload);
        validationData = 0;
    }

    function postOp(
        uint8 mode,
        bytes calldata context,
        uint256 actualGasCost
    ) external nonReentrant {
        if (msg.sender != address(entryPoint)) revert OnlyEntryPoint();

        // En ERC-4337 v0.6: mode 0 = operación exitosa, mode 1 = operación interna revertida (igual se cobra gas).
        // mode 2 = reintento tras fallo en postOp; no intentamos cobrar de nuevo para no bloquear el ciclo.
        if (mode == 2) return;

        (address user, uint256 maxTnusdCharged, bytes memory permitPayload) = abi.decode(
            context,
            (address, uint256, bytes)
        );

        if (permitPayload.length == 224) {
            (uint256 value, uint256 deadline, uint8 v, bytes32 r, bytes32 s) = abi.decode(
                permitPayload,
                (uint256, uint256, uint8, bytes32, bytes32)
            );
            try IERC20Permit(tnusdToken).permit(user, address(this), value, deadline, v, r, s) {
            } catch {
                // Si el allowance ya existía o permit ya fue usado, continuamos y validamos allowance abajo
            }
        }

        uint256 actualTNUSDCost = getTNUSDAmountForNative(actualGasCost);
        if (actualTNUSDCost > maxTnusdCharged) {
            actualTNUSDCost = maxTnusdCharged;
        }

        if (actualTNUSDCost > 0) {
            uint256 currentAllowance = IERC20(tnusdToken).allowance(user, address(this));
            if (currentAllowance < actualTNUSDCost) {
                revert InsufficientTNUSDAllowance(actualTNUSDCost, currentAllowance);
            }
            IERC20(tnusdToken).safeTransferFrom(user, address(this), actualTNUSDCost);
            emit GasPaidInTNUSD(user, actualTNUSDCost, actualGasCost, mode);
        }
    }

    function withdrawTokens(address recipient, uint256 amount) external onlyOwner {
        if (recipient == address(0)) revert InvalidAddress();
        if (amount == 0) revert InvalidValue();
        IERC20(tnusdToken).safeTransfer(recipient, amount);
        emit TokensWithdrawn(tnusdToken, recipient, amount);
    }
}