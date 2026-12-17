# Política de Privacidade do kMemo

_Última atualização: 16 de dezembro de 2026_

O kMemo não recolhe, recebe, vende nem partilha os teus dados pessoais. Não há
conta, análises de utilização, publicidade nem relatórios de erros. As tuas
notas, imagens, etiquetas e definições ficam no teu dispositivo.

Não há cookies, pixels de rastreio nem SDKs de terceiros, e a aplicação não tem
web view. O autor não guarda qualquer cópia dos teus dados, por isso não há nada
para reter, transferir ou perder do lado dele.

## Dados guardados no dispositivo

O kMemo guarda as notas, blocos, etiquetas, imagens, definições e a informação
necessária para as sincronizar numa base de dados SQLite local e em ficheiros
no armazenamento privado da aplicação. O token do kDrive ou a palavra-passe
WebDAV e a frase-passe de encriptação opcional ficam no armazenamento seguro do
sistema, quando disponível.

Os dados locais não estão encriptados em repouso. A encriptação opcional protege
apenas as cópias sincronizadas com um servidor remoto. Quem tiver acesso ao
dispositivo ou aos seus ficheiros consegue ler as notas. Podes apagar tudo com
"Eliminar todos os dados da aplicação", nas definições, ou desinstalando a
aplicação.

## Ligações à rede que inicias

O kMemo só se liga à rede quando escolhes uma funcionalidade:

- **Sincronização (kDrive ou WebDAV).** Quando configuras um servidor e
  sincronizas, as notas, etiquetas, imagens, definições, registos de anexos e
  registos de notas eliminadas definitivamente são enviados para o destino que
  escolheste: o kDrive da Infomaniak ou um servidor WebDAV que indiques. O
  fornecedor vê o teu endereço IP e as credenciais que configuraste. Se
  definires uma frase-passe, os dados são encriptados no dispositivo antes do
  envio; a frase-passe nunca é enviada. O autor da aplicação não recebe nenhum
  destes dados. Ao kDrive aplica-se a política de privacidade da Infomaniak.
- **Pré-visualizações de links.** Os metadados e a imagem de um link só são
  obtidos quando escolhes pré-visualizar ou abrir o link. O site recebe o teu
  endereço IP e o user agent `kMemo`. As pré-visualizações ficam em cache no
  dispositivo e não são sincronizadas.
- **Verificação de atualizações.** O botão "Verificar atualizações" contacta a
  API de releases do GitHub, que recebe o teu endereço IP e a versão da
  aplicação no user agent.
- **Feedback e código-fonte.** Estas entradas abrem o `github.com` no teu
  navegador, onde se aplica a política de privacidade do GitHub.
- **Exportações e partilha.** Uma exportação `.docx` enviada para o servidor
  configurado não é encriptada; uma cópia `.kmbak` só é encriptada se definires
  uma frase-passe. Uma partilha vai para a aplicação que escolheres.

Não são transmitidos quaisquer outros dados. O kMemo pede apenas a permissão de
Internet; as imagens são escolhidas através da galeria ou da câmara do sistema.

## Os teus direitos

Como o autor da aplicação não recebe os teus dados, não há nada guardado do lado
dele para consultar, corrigir ou apagar. Podes remover os dados do dispositivo a
qualquer momento nas definições ou desinstalando a aplicação, e apagar as
cópias sincronizadas no servidor que configuraste.

## Crianças

O kMemo não se destina a crianças e não recolhe dados delas.

## Alterações

Se esta política mudar, a data acima é atualizada e a nova versão é publicada
neste endereço. As alterações relevantes são indicadas nas notas de lançamento.

## Contacto

Dúvidas sobre esta política: abre uma issue em
<https://github.com/marotoweb/kmemo/issues> ou escreve para <kmemo@ik.me>.
