import { http, createConfig } from 'wagmi';
import { baseSepolia } from 'wagmi/chains';
import { coinbaseWallet, metaMask } from 'wagmi/connectors';

export const wagmiConfig = createConfig({
  chains: [baseSepolia],
  connectors: [
    coinbaseWallet({
      appName: 'Voting DApp',
      preference: 'smartWalletOnly',
    }),
    metaMask(),
  ],
  ssr: true,
  transports: {
    [baseSepolia.id]: http(),
  },
});
