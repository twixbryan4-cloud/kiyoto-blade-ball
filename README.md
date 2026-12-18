# KIYOTO Servers

Painel para entrar em outra sala pública do mesmo lugar em uma experiência que você administra. Requer os dois scripts publicados pelo Roblox Studio.

## Instalação

1. Em `ServerScriptService`, crie um **Script** e cole o conteúdo de [ServerPanel.server.lua](ServerPanel.server.lua).
2. Em `StarterPlayer → StarterPlayerScripts`, crie um **LocalScript** e cole o conteúdo de [ServerPanel.client.lua](ServerPanel.client.lua).
3. Publique o lugar. No Studio você pode visualizar o painel. Para testar o teleporte, abra duas salas públicas distintas da versão publicada no aplicativo Roblox.

## Usar em duas contas

Na aba **Meu servidor**, toque em **Selecionar ID** e use **Copiar** no menu do celular ou Ctrl+C no computador. Se necessário, mantenha o dedo sobre o campo e escolha **Selecionar tudo**. Mantenha a sala ativa. Se o último jogador sair, ela pode fechar.

Na outra conta, entre em uma sala pública do mesmo lugar. Abra a aba **Teleportar** e cole o JobId completo em **Servidor de destino** e toque em **Teleportar**. Confira o ID ao chegar. Uma sala cheia, encerrada ou sem acesso pode impedir a entrada. O código curto da lista de servidores não é suficiente.

Use **−** para minimizar e **KIYOTO** para reabrir. **×** fecha até a próxima entrada no jogo.

O servidor fixa o PlaceId, valida o formato do ID e limita pedidos repetidos. O Roblox controla o acesso. O painel não busca pessoas nem usa credenciais de servidores reservados.
