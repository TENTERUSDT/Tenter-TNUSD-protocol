# Tenter USD (TNUSD) Protocol

Official smart contracts, technical whitepapers, and brand assets for **Tenter USD (TNUSD)**, issued by **Tenter Holding Inc.** (Miami, FL).

> **Notice:** Tenter USD (TNUSD) is independent and is not affiliated with or endorsed by Tether (USDT).

## Token & Protocol Overview
- **Token Symbol:** `TNUSD`
- **Decimals:** `6`
- **Proxy Address:** `0x5cf4D0F64B2a4FF79775a5a4c63308fe20B76022`
- **Implementation Address (UUPS):** `0x6E2b1Ef8D225eeb6EDb42E43C2738B22FdE82922`
- **Safe Multisig:** `0x6276574099716b9be687db1eB9A5005fe28F380e`
- **Supported Networks:** BSC, Polygon, Base, Arbitrum, Optimism, Avalanche, Ethereum, and Robinhood.
- **Registration:** FinCEN MSB BSA ID `31000322060808` (Tracking ID `MRX26-00002155`).

## TNUSDPaymasterV2 Deployments

ERC-4337 Paymaster (`Tenter Paymaster`) contracts sponsoring gas fees settled in `TNUSD`. Administered by the Safe multisig (`0x6276574099716b9be687db1eB9A5005fe28F380e`).

| Network | Chain ID | Paymaster V2 Address |
| :--- | :---: | :--- |
| BSC | 56 | `0xCEdcC8d59f8F5914f656Aec8E8992c91B4090788` |
| Base | 8453 | `0x82fca2524859d39Ff6b61c31b3AfdD9B228eA481` |
| Ethereum | 1 | `0x810Fd7142fb12486e7B17f83B93169858Fa90C54` |
| Robinhood | 4663 | `0x6598cC92ce5a951341f70bF1E8087EABdb211153` |
| Avalanche | 43114 | `0x12Dd69D3fa53FE04954AC9Ce72034C05F6eB46a9` |
| Arbitrum | 42161 | `0x612cEF4362545aB084eeB410Fdc60C7fe50b5d24` |
| Optimism | 10 | `0x2411F3934A9423b5EFa30B523aEEBc099a40A293` |
| Polygon | 137 | `0x801Ab654049E506d60D01c22143961DAd4188c83` |

## Repository Contents
- Smart contracts: `TenterUSD.sol`, `TenterUSDProxy.sol`, `TenterPSM_V3.sol`, `TenterStaking.sol`, `TNUSDCrossChainRouter.sol`, `TNUSDPaymaster.sol`, `TNUSDPaymasterV2.sol`, `TNUSDSpokeRouter.sol`
- Technical whitepapers (English and Spanish PDFs)
- Brand asset: `logo.png`

## SDK & ABI Artifacts (npm / GitMyABI)

External integrators, market makers, and liquidity providers can install the verified ABI artifacts directly via npm without cloning the full repository:

- **GitMyABI Portal:** [https://gitmyabi.com/teams/etherscan/projects/tnusd-5cf4d0f6](https://gitmyabi.com/teams/etherscan/projects/tnusd-5cf4d0f6)
- **npm Package:** `@gitmyabi/tnusd@latest`

### Installation

```bash
npm install @gitmyabi/tnusd@latest
```

