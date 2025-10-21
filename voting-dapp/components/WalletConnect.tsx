'use client';

import {
  ConnectWallet,
  Wallet,
  WalletDropdown,
  WalletDropdownDisconnect,
} from '@coinbase/onchainkit/wallet';
import {
  Address,
  Avatar,
  Name,
  Identity,
  EthBalance,
} from '@coinbase/onchainkit/identity';

export function WalletConnect() {
  return (
    <div className="flex justify-end">
      <Wallet>
        <ConnectWallet className="bg-gradient-to-r from-blue-600 to-purple-600 hover:from-blue-700 hover:to-purple-700 text-white font-semibold px-6 py-3 rounded-xl shadow-lg hover:shadow-xl transition-all duration-300">
          <Avatar className="h-6 w-6" />
          <Name className="text-white" />
        </ConnectWallet>
        <WalletDropdown className="bg-gray-900/95 backdrop-blur-xl border border-gray-800 rounded-2xl shadow-2xl">
          <Identity
            className="px-4 pt-3 pb-2 hover:bg-gray-800/50 rounded-t-2xl transition-colors"
            hasCopyAddressOnClick
          >
            <Avatar />
            <Name className="text-white" />
            <Address className="text-gray-400" />
            <EthBalance className="text-gray-300" />
          </Identity>
          <WalletDropdownDisconnect className="hover:bg-red-500/10 text-red-400 hover:text-red-300 transition-colors" />
        </WalletDropdown>
      </Wallet>
    </div>
  );
}
