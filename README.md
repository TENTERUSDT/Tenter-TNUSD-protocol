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

## Repository Contents
- Smart contracts: `TenterUSD.sol`, `TenterUSDProxy.sol`, `TenterPSM_V3.sol`, `TenterStaking.sol`, `TNUSDCrossChainRouter.sol`, `TNUSDPaymaster.sol`, `TNUSDSpokeRouter.sol`
- Technical whitepapers (English and Spanish PDFs)
- Brand asset: `logo.png`

## SDK & ABI Artifacts (npm / GitMyABI)

External integrators, market makers, and liquidity providers can install the verified ABI artifacts directly via npm without cloning the full repository:

- **GitMyABI Portal:** [https://gitmyabi.com/teams/etherscan/projects/tnusd-5cf4d0f6](https://gitmyabi.com/teams/etherscan/projects/tnusd-5cf4d0f6)
- **npm Package:** `@gitmyabi/tnusd@latest`

### Installation

```bash
npm install @gitmyabi/tnusd@latest
