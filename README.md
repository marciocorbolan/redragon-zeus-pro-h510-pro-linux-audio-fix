# Redragon Zeus Pro (H510-PRO): correção de chiado e pipocos no Linux

<p align="center">
  <a href="https://www.redragon.com.br/zeus-pro">
    <img src="docs/img/redragon-zeus-pro.png" alt="Headset Redragon Zeus Pro (H510-PRO)" width="320">
  </a>
</p>

Correção para **ruído, chiado e pipocos** no headset
[**Redragon Zeus Pro (H510-PRO Wireless)**](https://www.redragon.com.br/zeus-pro) quando ele é
usado no Linux pelo **receptor USB sem fio** (o *dongle*, aquele pequeno adaptador que vem com o
fone e se liga numa porta USB). Pelo Bluetooth o som é limpo; pelo receptor USB, não.

Tudo foi feito e testado com o Redragon Zeus Pro (H510-PRO). Outros modelos feitos sobre o
mesmo projeto, como o [Redragon Zeus X RGB](https://www.redragon.com.br/zeus-x-rgb), podem ser
compatíveis, mas não foram testados (veja [Modelos e outros receptores](#modelos-e-outros-receptores)).

O projeto traz um script, ou seja, um arquivo com uma sequência de comandos prontos. Com ele
você pode:

- **aplicar** a correção com um único comando;
- **adaptar** a correção ao receptor de outro modelo de fone, com `h510-audio detectar`;
- **desfazer** a correção, se quiser, e voltar o som ao padrão do sistema.

Depois de aplicada, a correção continua valendo mesmo com as atualizações do sistema: ela fica
na sua pasta pessoal, e as atualizações não mexem nela. Se uma atualização mudar o formato da
configuração, basta aplicar de novo; o script detecta a versão e grava no formato certo.

**Em resumo:**

1. [Confirme que o seu caso é este](#antes-de-começar-confirme-que-o-seu-caso-é-este) (5 minutos
   de teste).
2. [Instale o script e aplique a correção](#instalação) (alguns comandos para copiar e colar).
3. Confira o resultado em **Configurações → Som**.

## Sumário

- **Guia rápido e uso**
  - [Antes de começar: confirme que o seu caso é este](#antes-de-começar-confirme-que-o-seu-caso-é-este)
  - [Requisitos](#requisitos)
  - [Instalação](#instalação)
  - [Uso](#uso)
    - [Como ler o `status`](#como-ler-o-status)
  - [Se os pipocos continuarem](#se-os-pipocos-continuarem)
  - [Relatar problemas](#relatar-problemas)
  - [Modelos e outros receptores](#modelos-e-outros-receptores)
    - [Como usar em outros modelos](#como-usar-em-outros-modelos)
    - [O que o `detectar` faz (para conferir à mão)](#o-que-o-detectar-faz-para-conferir-à-mão)
  - [Desinstalar](#desinstalar)
- **Referência técnica e bastidores**
  - [O problema](#o-problema)
  - [Causas encontradas](#causas-encontradas)
  - [Já tentou alguma solução da internet e não funcionou?](#já-tentou-alguma-solução-da-internet-e-não-funcionou)
  - [Configuração gerada](#configuração-gerada)
  - [Estrutura](#estrutura)
  - [Contribuindo](#contribuindo)
  - [Licença](#licença)

## Antes de começar: confirme que o seu caso é este

> **Atenção:** este projeto nasceu de um problema específico: apenas no Linux, ao usar o fone no
> modo sem fio com receptor USB, o áudio apresentava estalos ("pipocos") e chiado. No mesmo
> computador e com o mesmo receptor USB, o fone funcionava normalmente no Windows, assim como o
> modo Bluetooth funciona sem problemas tanto no Linux quanto no Windows.
>
> Antes de aplicar, verifique se o seu caso corresponde ao cenário testado. A correção altera
> apenas a comunicação do Linux com o fone; ela não resolve defeitos físicos nem falhas de sinal
> ou interferência de rádio.

Ruído e pipocos no som podem ter várias origens: um cabo com mau contato, a bateria do fone
fraca, uma porta USB com defeito, o fone longe demais do receptor ou outros aparelhos sem fio
atrapalhando o sinal. Nesses casos, nenhuma configuração no Linux vai resolver, e você perderia
tempo aplicando a correção.

Por isso, a recomendação é fazer um teste simples de comparação **antes** de usar a correção.
Se você tiver o Windows disponível no mesmo computador (ou em outro), use o fone das mesmas
formas nos dois sistemas e compare:

| Forma de conexão | No Windows | No Linux |
| ----- | ----- | ----- |
| Cabo USB (se o seu modelo tiver) | ? | ? |
| Receptor USB sem fio (dongle) | ? | ? |
| Bluetooth | ? | ? |

Algumas dicas para o teste ser justo:

- Ligue o receptor USB (ou o cabo) **direto numa porta do computador ou notebook**, sem hub USB,
  extensor ou dock no meio. Esses intermediários podem causar falhas no som por conta própria e
  confundir o resultado do teste.
- Use a **mesma porta USB**, a **mesma distância** e o **mesmo lugar** nos dois sistemas.
- Toque a **mesma música ou vídeo**, com o volume parecido, por alguns minutos.
- Deixe o fone **carregado**.

Como ler o resultado:

- **Ruim no Windows e no Linux:** o problema provavelmente é físico ou de sinal (fone, cabo,
  porta, bateria ou interferência). Esta correção não vai ajudar. Vale testar outra porta USB,
  aproximar o fone do receptor ou procurar a assistência técnica.
- **Receptor USB bom no Windows e ruim no Linux:** este é exatamente o caso que o projeto
  resolve. Siga para os [Requisitos](#requisitos) e [Instalação](#instalação).
- **Cabo USB bom no Windows e ruim no Linux:** pode ser o mesmo problema, mas este caso não foi
  testado.
- **Ruim só no Bluetooth:** é outro problema, que esta correção não cobre.

Não tem Windows à mão? Compare pelo menos o Bluetooth com o receptor USB no próprio Linux. Se o
Bluetooth estiver limpo e o receptor USB com chiado ou pipocos, é um forte sinal de que o seu
caso é este.

## Requisitos

- **Linux com PipeWire e WirePlumber**, o sistema de som padrão do Ubuntu desde a versão 22.10
  e da maioria das distribuições atuais. Para conferir, rode `wpctl status` no terminal: se
  aparecer uma lista de dispositivos de som, está tudo certo.
- Os programas `wpctl`, `pw-dump`, `amixer` e `python3`. No Ubuntu, eles normalmente já vêm
  instalados. Para garantir, instale todos de uma vez (o que já estiver instalado é mantido):

  ```bash
  sudo apt install wireplumber pipewire-bin alsa-utils python3
  ```

  Se faltar algum, o script também avisa qual é e como instalá-lo, sem alterar nada.
- Não é preciso `sudo` para usar o script: tudo fica na sua pasta pessoal.

Testado em Ubuntu 26.04.1 LTS, kernel 7.0, PipeWire 1.6.2, WirePlumber 0.5.13.

## Instalação

A correção é feita pelo script [`h510-audio`](h510-audio), um arquivo de texto com os comandos
que o projeto executa. Você pode clicar no nome para abri-lo e ler o que ele faz antes de instalar.

> **Nota:** Se você já criou um arquivo `.lua` para o fone dentro de
> `~/.config/wireplumber/main.lua.d/` seguindo tutoriais da internet, apague-o antes de
> prosseguir para evitar conflitos (entenda o motivo em [Já tentou alguma solução da internet e não funcionou?](#já-tentou-alguma-solução-da-internet-e-não-funcionou)).

Abra o **Terminal** (no Ubuntu, atalho `Ctrl+Alt+T`) e cole os comandos abaixo, um bloco por
vez (no terminal, colar é `Ctrl+Shift+V`).

1. Baixe o projeto e instale o script na sua pasta pessoal:

   ```bash
   git clone https://github.com/marciocorbolan/redragon-zeus-pro-h510-pro-linux-audio-fix.git
   cd redragon-zeus-pro-h510-pro-linux-audio-fix
   install -D -m 755 h510-audio ~/.local/bin/h510-audio
   ```

   Se o terminal disser que o `git` não foi encontrado, instale-o com `sudo apt install git`.
   Outra opção é baixar o projeto pelo botão **Code → Download ZIP** no GitHub, extrair o arquivo
   e rodar o comando `install` de dentro da pasta extraída.

2. Com o receptor USB conectado, aplique a correção:

   ```bash
   h510-audio aplicar
   ```

   O resultado deve ser parecido com este:

   ![Terminal mostrando a saída do h510-audio aplicar, terminando em "Pronto"](docs/img/aplicar.png)

   Se aparecer `h510-audio: comando não encontrado`, é porque o sistema ainda não procura
   programas na pasta `~/.local/bin`. Isso acontece quando a pasta acabou de ser criada: o
   sistema só passa a usá-la depois que você sai da sessão e entra de novo. Até lá, use o
   caminho completo:

   ```bash
   ~/.local/bin/h510-audio aplicar
   ```

3. Confira o resultado em **Configurações → Som**: em "Dispositivo de saída" deve aparecer
   **"Saída analógica - H510-PRO Wireless headset"**; se estiver outra, escolha essa. Não
   escolha "Saída digital (S/PDIF)". O script não define a saída padrão por conta própria, para
   não atrapalhar a troca entre Bluetooth e receptor pelo botão do fone.

   ![Configurações → Som com "Saída analógica - H510-PRO Wireless headset" selecionada](docs/img/som-saida.png)

O som pode parar por uns 3 segundos enquanto o script reinicia o sistema de som; isso é normal.
A correção fica salva: não é preciso rodar o comando de novo ao reiniciar o computador nem ao
desligar e religar o receptor.

## Uso

| Comando | O que faz |
| ----- | ----- |
| `h510-audio aplicar` | Cria a configuração, reinicia o som, ativa o perfil analógico e põe o volume interno do receptor no máximo |
| `h510-audio status` | Mostra se a correção está ativa (veja o exemplo abaixo) |
| `h510-audio prioridade` | Ativa a [ordem automática de saídas](#prioridade-entre-cabo-usb-bluetooth-e-receptor) |
| `h510-audio prioridade configurar` | Permite selecionar as saídas pelo nome |
| `h510-audio prioridade remover` | Desativa a ordem automática configurada pelo script |
| `h510-audio reset` | Remove a configuração e as preferências de som salvas (volumes, perfis, saída padrão), guardando uma cópia, e reinicia o som |
| `h510-audio detectar` | Para outros modelos: testa o receptor e, se você confirmar, aplica a correção nele (veja [Como usar em outros modelos](#como-usar-em-outros-modelos)) |
| `h510-audio desinstalar` | Remove a configuração, o receptor escolhido e o próprio script, e reinicia o som, sem mexer nas preferências de som salvas (veja [Desinstalar](#desinstalar)) |

Se o chiado ou os pipocos voltarem (por exemplo, depois de uma atualização que mudou o formato
da configuração), rode de novo:

```bash
h510-audio aplicar
```

Se ainda assim o problema continuar, faça uma limpeza completa antes de aplicar:

```bash
h510-audio reset && h510-audio aplicar
```

> **Atenção:** `reset` apaga as preferências de som salvas de **todos** os dispositivos, não só
> do fone: volumes e qual saída/entrada é a padrão (por exemplo, as caixas de som ou o microfone
> do notebook). Depois dele, confira essas escolhas em **Configurações → Som**. Uma cópia do que
> foi removido fica em `~/.local/share/h510-audio/backup-<data-hora>/`.

### Prioridade entre cabo USB, Bluetooth e receptor

No WirePlumber 0.5 ou superior, você pode configurar a ordem automática do fone para
preferir **cabo USB > Bluetooth > receptor 2,4 GHz**.

Se você usa o H510-PRO, pareie o fone pelo Bluetooth e rode:

```bash
h510-audio prioridade
```

Para selecionar as saídas pelo nome, conecte o receptor e deixe disponíveis as saídas
de cabo e Bluetooth que quiser cadastrar. Depois rode:

```bash
h510-audio prioridade configurar
```

Se você já cadastrou um receptor com `h510-audio detectar`, o script usa esse receptor e pede
apenas as outras saídas. Você pode pular o cabo e o Bluetooth. As regras ficam salvas e são
aplicadas quando as saídas cadastradas voltam a ficar disponíveis.

O comando reinicia o sistema de som para aplicar a regra. Uma saída escolhida manualmente em
**Configurações → Som** continua tendo precedência enquanto estiver disponível.

Para remover a regra e manter a correção do receptor, rode:

```bash
h510-audio prioridade remover
```

Os comandos `reset` e `desinstalar` também removem a regra.

### Como ler o `status`

Exemplo com a correção ativa:

```
WirePlumber: 0.5.13  (formato: .conf)
Configs do H510:
  ~/.config/wireplumber/wireplumber.conf.d/50-h510.conf
Mixer de hardware (placa 2):
  Front Left: Playback 100 [100%] [0.39dB] [on]
  Front Right: Playback 100 [100%] [0.39dB] [on]
  Mono: Playback 100 [100%] [0.39dB] [on]
Propriedades aplicadas pelo WirePlumber:
  api.alsa.ignore-dB = "true"
  api.alsa.soft-mixer = "true"
Saída do dongle:
  *   58. H510-PRO Wireless headset Estéreo analógico [vol: 0.40]
  api.alsa.headroom = "1536"
  session.suspend-timeout-seconds = "0"
```

O que conferir:

- **Configs do H510** mostra um arquivo, e não `nenhuma`.
- **Mixer de hardware** está em `[100%]` nas três linhas.
- **Propriedades aplicadas** mostra `ignore-dB` e `soft-mixer` como `"true"`.
- **Saída do dongle** mostra **Estéreo analógico**. O `*` no início indica que é a saída
  padrão, e o `vol` é o volume atual (0.40 = 40%).

O `headroom` aparece maior que o configurado (1536 em vez de 1024) porque, em receptores USB
como este, o PipeWire soma um bloco de som (o `period-size`, 512 aqui) à folga. Isso é normal.
Se você fez o item 3 de [Se os pipocos continuarem](#se-os-pipocos-continuarem), essa soma
deixa de existir: aparece só o valor configurado (1024) e também a linha
`api.alsa.disable-tsched = "true"`, que sem esse ajuste não aparece.

Se aparecer `Dongle H510 não conectado.`, confira se o receptor está ligado na porta USB. Enquanto
nenhum receptor tiver sido escolhido com o `detectar`, o status mostra também `Se o seu fone é de
outro modelo, rode: h510-audio detectar`; isso é só uma lembrança, e aparece mesmo com o
H510-PRO. Se o receptor estiver ligado e o seu fone for de outro modelo, siga essa dica (veja
[Como usar em outros modelos](#como-usar-em-outros-modelos)).

## Se os pipocos continuarem

Primeiro, confira com `h510-audio status` se a correção está ativa (veja
[Como ler o `status`](#como-ler-o-status)).

**Para descobrir de onde vêm os pipocos,** rode `pw-top` no terminal com uma música tocando e
procure a linha em que a última coluna (`NAME`) começa com `alsa_output.usb-XiiSound` (é o
receptor). Se o número da coluna `ERR` aumentar quando o pipoco acontece, o som está chegando
atrasado: aumente a folga (item 2). Se continuar em 0, o PipeWire está entregando o som no
tempo certo: tente o item 1 (caminho USB) e, se não resolver, o item 3.
Para sair do `pw-top`, aperte `q`.

![pw-top mostrando a linha do receptor, com a coluna ERR em 0](docs/img/pw-top.png)

Se a correção estiver ativa e os pipocos continuarem, tente, nesta ordem:

1. **Ligue o receptor direto numa porta do computador**, sem hub USB. Este receptor usa um
   padrão USB antigo e lento (USB 1.1) e, atrás de um hub simples, dividindo espaço com
   receptores de mouse e teclado, pode perder pedaços do som.
2. **Aumente a folga do envio de som** (o padrão é 1024):

   ```bash
   H510_HEADROOM=2048 h510-audio aplicar
   ```

   Para conferir se valeu, rode `h510-audio status` e veja a linha `api.alsa.headroom` em
   "Saída do dongle": o número deve ser maior que 2048, porque o PipeWire soma uma folga
   própria (veja [Como ler o `status`](#como-ler-o-status)). Depois, ouça música por alguns
   minutos, se puder com o `pw-top` aberto (veja acima). Se os pipocos sumirem, mantenha assim.

   **Atenção:** Sempre que você rodar `h510-audio aplicar` de novo, repita o
   `H510_HEADROOM=2048` na frente; sem ele, a folga volta para 1024. Se não fizer diferença,
   volte ao padrão rodando só `h510-audio aplicar`.

3. *(Avançado, ainda não testado)* **Troque a forma de agendar o envio de som.** Vale para o
   WirePlumber 0.5 ou mais novo (Ubuntu 24.10 em diante). Para saber a sua versão, rode
   `h510-audio status` e veja a primeira linha. No WirePlumber 0.4, pule este item.

   Abra o arquivo de configuração no editor de texto:

   ```bash
   gnome-text-editor ~/.config/wireplumber/wireplumber.conf.d/50-h510.conf
   ```

   Na **Regra 2** (a que começa com `# Regra 2: vale para a saída de som do fone`), acrescente a
   linha `api.alsa.disable-tsched = true` logo abaixo de `api.alsa.headroom = 1024`. O trecho
   deve ficar assim:

   ```
           # mais folga no envio do som ao receptor: evita pipocos durante a reprodução
           api.alsa.headroom = 1024
           api.alsa.disable-tsched = true
         }
   ```

   Os espaços no começo da linha não importam; alinhar com a linha de cima só deixa o arquivo
   mais fácil de ler.

   Salve, feche o editor e reinicie o som:

   ```bash
   systemctl --user restart wireplumber pipewire pipewire-pulse
   ```

   Para conferir se valeu, rode `h510-audio status`: em "Saída do dongle" deve aparecer a
   linha `api.alsa.disable-tsched = "true"`. Depois, ouça música por alguns minutos, como no
   item 2.

   **Atenção:** rodar `h510-audio aplicar` de novo regrava o arquivo e apaga essa linha. Por
   isso, esse também é o jeito de desfazer o ajuste, se ele não fizer diferença.

## Relatar problemas

Se a correção não resolveu, ou se algo deu errado, [abra uma *issue* no
GitHub](https://github.com/marciocorbolan/redragon-zeus-pro-h510-pro-linux-audio-fix/issues/new).
Uma *issue* é um pedido de ajuda público: fica registrado no projeto e ajuda outras pessoas com
o mesmo problema. É preciso ter uma conta no GitHub, que é gratuita. Para facilitar, inclua:

- o modelo do fone e a distribuição Linux, com a versão (por exemplo, Ubuntu 26.04);
- a saída de `wireplumber --version`;
- a saída de `h510-audio status`;
- o que você ouve (chiado, pipocos, estalos) e quando acontece (sempre, ao começar o som, no
  meio da música);
- se já seguiu os passos de [Se os pipocos continuarem](#se-os-pipocos-continuarem).

## Modelos e outros receptores

O H510-PRO é vendido como **Redragon Zeus Pro**, mas segue um projeto *white label*: o mesmo
hardware é comercializado por outras marcas com outro nome. O Zeus Pro é o modelo de
referência e o único testado: todo o diagnóstico, os testes e os exemplos deste projeto foram
feitos com ele.

| Modelo | Situação |
| ----- | ----- |
| [Redragon Zeus Pro (H510-PRO)](https://www.redragon.com.br/zeus-pro) | **Testado** |
| [Redragon Zeus X RGB](https://www.redragon.com.br/zeus-x-rgb) | Mesmo projeto, possivelmente compatível (não testado) |
| Havit H2015 Pro | Mesmo projeto, possivelmente compatível (não testado) |
| Havit H2002D | Mesmo projeto, possivelmente compatível (não testado) |

Como o problema está no receptor, o que importa é o receptor que vem com o fone, e não o fone
em si. Se você testar um desses modelos, conte o resultado abrindo uma *issue* (a aba **Issues**,
no topo da página do projeto no GitHub), com a saída dos comandos `lsusb` e `wpctl status`.

### Como usar em outros modelos

O script foi feito para o receptor do H510-PRO (ID USB `040b:0897`). Versões de outras marcas
(como os modelos da Havit) podem aparecer com outro nome ou ID, e a mesma falha na faixa de
volume também aparece em outros headsets sem fio com receptor USB.

Nesses casos, o script não reconhece o receptor automaticamente e avisa que o receptor não está
conectado. Rode então:

```bash
h510-audio detectar
```

Ele lista as placas de som USB conectadas, pergunta qual é o receptor do seu fone, mostra a
faixa de volume que o receptor informa ao Linux e diz se é o mesmo problema. Só aplica a
correção se você responder `s`; com qualquer outra resposta, nada é alterado. Exemplo com o
H510-PRO (sua lista terá outros nomes):

```
Placas de som USB conectadas:
  1) FIFINE K690 Microphone  (ID USB 3142:0006, placa 1)
  2) H510-PRO Wireless headset  (ID USB 040b:0897, placa 2)
Qual é o receptor do seu fone? [1-2] 2

Faixa de volume que o receptor informa ao Linux:
  PCM Playback Volume: de 0,00 a 0,39 dB
  PCM Playback Volume: de 0,00 a 0,39 dB
Faixa menor que 1 dB: é o mesmo problema do H510-PRO.
  nome: H510-PRO Wireless headset
  perfil: output:analog-stereo+input:mono-fallback
Aplicar a correção neste receptor? [s/N]
```

Se a faixa for normal (1 dB ou mais), ou se o aparelho escolhido não tiver volume de saída
(uma webcam, por exemplo), ele avisa que a correção não ajuda e para sem mudar nada.

A escolha fica guardada em `~/.config/h510-audio/receptor`, e a partir daí `aplicar` e `status`
valem para esse receptor. O `reset` apaga a escolha (guardando uma cópia) e o script volta a
valer para o H510-PRO.

### O que o `detectar` faz (para conferir à mão)

*Para quem tem alguma experiência no terminal.*

1. Descobre o ID USB do receptor:

   ```bash
   lsusb | grep -i headset
   ```

   ```
   Bus 001 Device 013: ID 040b:0897 Weltrend Semiconductor H510-PRO Wireless headset
   ```

2. Descobre o nome com que o Linux identifica o receptor:

   ```bash
   wpctl status | grep -i headset
   ```

   ```
    │      51. H510-PRO Wireless headset           [alsa]
   ```

   Com o número da linha `[alsa]`: `wpctl inspect 51 | grep device.name` mostra
   `alsa_card.usb-XiiSound_Technology_Corporation_H510-PRO_Wireless_headset-00`.

3. Confere se a faixa de volume é absurda (troque `2` pelo número da placa do receptor, que
   aparece em `cat /proc/asound/cards`):

   ```bash
   amixer -c 2 cget name='PCM Playback Volume'
   ```

   ```
     | dBminmax-min=0.00dB,max=0.39dB
   ```

   Se de 0% a 100% a variação for de menos de 1 dB, é o mesmo problema.

4. Guarda esses dados em `~/.config/h510-audio/receptor` e roda o `aplicar`. Não é preciso
   editar o script.

## Desinstalar

Para remover a correção e o script:

```bash
h510-audio desinstalar
```

Ele apaga a configuração, o receptor escolhido com o `detectar` e o script instalado em
`~/.local/bin`, e reinicia o som. As preferências de som salvas (volumes e saída/entrada padrão)
são mantidas; se quiser apagá-las também, rode `h510-audio reset` antes. Rodado de dentro da
pasta do projeto (`./h510-audio desinstalar`), ele não apaga a cópia que está lá, só a
instalada.

Se preferir fazer à mão, os comandos equivalentes são:

```bash
rm -f ~/.config/wireplumber/wireplumber.conf.d/50-h510.conf ~/.config/wireplumber/main.lua.d/50-h510.lua
rm -f ~/.local/bin/h510-audio
rm -rf ~/.config/h510-audio
systemctl --user restart wireplumber pipewire pipewire-pulse
```

O volume interno do receptor continua no máximo, o que não causa problema. A pasta de backup
(`~/.local/share/h510-audio/`), se existir, pode ser apagada.

## O problema

| Conexão | Resultado no Linux |
| ----- | ----- |
| Bluetooth | Som limpo |
| Receptor USB sem fio | Chiado de fundo e pipocos |

Depois de descartar defeito do fone e interferência de rádio (veja
[Antes de começar](#antes-de-começar-confirme-que-o-seu-caso-é-este)), sobra uma explicação:
o problema está no **receptor USB**, e não no fone. Para o Linux, a "placa de som" é o
receptor: o computador conversa só com ele, e o fone recebe o som pelo ar. O receptor informa
ao Linux uma faixa de volume errada, e o Linux ainda o trata de um jeito que não combina com
ele. É por isso que o mesmo fone funciona bem pelo Bluetooth, que não passa pelo receptor.
A correção muda apenas o jeito como o Linux trata o receptor.

Foram encontradas três causas, explicadas abaixo. Você não precisa entendê-las para usar a
correção, porque o script cuida de tudo; elas estão aqui para quem quer entender o caso.

## Causas encontradas

### 1. O receptor informa errado a faixa de volume

O volume de um aparelho de som é medido em **decibéis (dB)**. Num fone comum, do volume mínimo
ao máximo há uma diferença de dezenas de dB. Este receptor, porém, informa ao Linux que o volume
dele vai de **0,00 dB a 0,39 dB**, o que é impossível.

Veja o que o receptor informa (só para ilustrar; você não precisa rodar este comando, e o `2` é
o número que o Linux deu ao receptor neste computador):

```
$ amixer -c 2 scontents
Simple mixer control 'PCM',0
  Front Left: Playback 0 [0%] [0.00dB] [on]
Simple mixer control 'PCM',1
  Mono: Playback 80 [80%] [0.31dB] [on]
```

O Linux acredita nesses números e, ao mexer no volume do próprio receptor, o deixa em posições
erradas, o que gera ruído.

**Solução:** o script manda o Linux ignorar esses números e controlar o volume por conta própria
(volume por software), deixando o volume interno do receptor sempre no máximo.

### 2. Perfil digital (IEC958) no lugar do analógico

Um mesmo dispositivo de som pode funcionar de mais de um jeito, e cada jeito é um **perfil**.
Para este receptor, as Configurações de som oferecem dois:

- **Estéreo analógico:** o jeito normal de mandar som para um fone de ouvido.
- **Estéreo digital (IEC958):** IEC958 é o nome técnico do **S/PDIF**, uma saída digital que
  placas de som e home theaters têm para ligar aparelhos por cabo óptico ou coaxial. O fone
  não tem essa saída.

Por dentro, o Linux dá nomes técnicos a esses perfis (veja o quadro mais abaixo). Nas
Configurações de som (Ubuntu 26.04), eles aparecem na lista "Dispositivo de saída" como
**"Saída analógica"** e **"Saída digital (S/PDIF)"**:

![Lista "Dispositivo de saída" aberta, com a saída analógica do H510-PRO marcada e a saída digital logo abaixo](docs/img/som-lista-saidas.png)

O perfil digital aparece por uma regra genérica do Linux para placas de som USB. Ele usa o
mesmo canal USB do analógico, mas é tratado de outro jeito pelo sistema. Se a saída digital
for escolhida uma vez nas Configurações de som, a escolha fica salva e passa a ser usada sempre.

**Solução:** o script fixa e ativa o perfil **Estéreo analógico**, o correto para este fone.

> **Nome técnico do perfil:** por dentro, o Linux chama o Estéreo analógico de
> `output:analog-stereo+input:mono-fallback`, que quer dizer "saída de som em estéreo
> (o fone) + entrada mono (o microfone)". Esse nome aparece neste guia e no arquivo de
> configuração, mas **não é um comando**: você não precisa digitá-lo nem colá-lo no terminal.
> O script cuida disso.

### 3. Pipocos quando o som começa ou no meio da música

Para economizar energia, o Linux desliga o receptor USB alguns segundos depois que o som para e
o religa quando um novo som começa; esse liga e desliga pode gerar um estalo. Além disso, o som
é enviado ao receptor em pequenos blocos, e se um bloco atrasa, ouve-se um pipoco.

**Solução preventiva:** o script mantém o receptor sempre ligado e dá uma folga maior para o
envio dos blocos de som. Essas duas medidas foram aplicadas junto com as outras, e os pipocos
sumiram, mas não ficou comprovado qual delas resolveu. Se os pipocos continuarem, veja
[Se os pipocos continuarem](#se-os-pipocos-continuarem).

O passo a passo completo do diagnóstico, com as medições, está em
[`docs/estudo.md`](docs/estudo.md).

## Já tentou alguma solução da internet e não funcionou?

Procurando por esse problema, você provavelmente vai encontrar tutoriais que mandam criar um
arquivo `.lua` dentro de `~/.config/wireplumber/main.lua.d/`. Essa receita funcionava, mas ficou
desatualizada: o **WirePlumber** (o programa do Linux que decide como cada dispositivo de som é
usado) mudou o formato das configurações na versão **0.5**. A partir dela, os arquivos `.lua`
passam a ser **ignorados**, e as configurações devem ser arquivos `.conf` em
`~/.config/wireplumber/wireplumber.conf.d/`.

No Ubuntu, isso acontece ao atualizar do **24.04 LTS** (ou anterior) para o **24.10 ou mais novo**
(25.04, 25.10, 26.04 LTS…). Uma correção em `.lua` que funcionava antes da atualização para de
funcionar depois dela. Detalhes e fontes em [`docs/estudo.md`](docs/estudo.md).

O pior é que nada avisa: o arquivo continua lá, nenhum erro aparece na tela e o som continua
ruim. O aviso só aparece no registro do sistema, que você pode consultar no terminal:

```bash
journalctl --user -u wireplumber | grep -i lua
```

Se aparecer uma linha como esta, o seu arquivo `.lua` está sendo ignorado:

```
wireplumber: Old configuration file detected: ~/.config/wireplumber/main.lua.d/50-h510.lua
```

Para saber qual versão do WirePlumber você tem, rode `wireplumber --version`.

Foi assim que este projeto começou: quando o problema apareceu, a primeira tentativa foi uma
dessas soluções em `.lua`. Ela deixou o som razoável por um tempo, mas parou de funcionar sem
aviso depois de uma atualização do Ubuntu. Por isso o script verifica a versão do WirePlumber e
gera a configuração no formato que ela entende.

Se você seguiu algum desses tutoriais, apague o arquivo `.lua` que criou para o fone antes de
usar o script, para as duas configurações não se misturarem caso você volte a uma versão
antiga do sistema. (Se o arquivo se chamar `50-h510.lua`, o comando `h510-audio reset` já o
guarda numa pasta de backup.)

## Configuração gerada

*Esta seção é para quem quer saber o que o script escreve. Para usar a correção, não é preciso
mexer em nada aqui.*

Para **WirePlumber 0.5+**, em `~/.config/wireplumber/wireplumber.conf.d/50-h510.conf`
(também em [`exemplos/50-h510.conf`](exemplos/50-h510.conf)):

```
monitor.alsa.rules = [
  {
    matches = [ { device.name = "~alsa_card.usb-XiiSound_Technology_Corporation_H510-PRO*" } ]
    actions = {
      update-props = {
        api.alsa.soft-mixer = true
        api.alsa.ignore-dB  = true
        device.profile      = "output:analog-stereo+input:mono-fallback"
      }
    }
  }
  {
    matches = [ { node.name = "~alsa_output.usb-XiiSound_Technology_Corporation_H510-PRO*" } ]
    actions = {
      update-props = {
        session.suspend-timeout-seconds = 0
        api.alsa.headroom = 1024
      }
    }
  }
]
```

O arquivo real tem também comentários explicando cada parte (por exemplo, `# Regra 1` e
`# Regra 2`); eles foram omitidos aqui. O texto completo está no exemplo.

O que cada linha faz:

| Linha | Causa que resolve |
| ----- | ----- |
| `api.alsa.soft-mixer = true` e `api.alsa.ignore-dB = true` | 1. Faixa de volume errada |
| `device.profile = "output:analog-stereo+input:mono-fallback"` | 2. Perfil digital |
| `session.suspend-timeout-seconds = 0` e `api.alsa.headroom = 1024` | 3. Pipocos |

Para **WirePlumber 0.4**, o equivalente em Lua está em
[`exemplos/50-h510-wp04.lua`](exemplos/50-h510-wp04.lua). Como registro, a primeira solução em
`.lua`, anterior a este projeto e que deixou de funcionar no WirePlumber 0.5, está em
[`exemplos/50-h510-antigo-wp04.lua`](exemplos/50-h510-antigo-wp04.lua).

No `.conf`, o `~` no início faz o nome do dispositivo ser buscado como um trecho (uma expressão
regular): a regra vale para todo nome que contenha `...H510-PRO`, então continua valendo se o
final do nome mudar. No `.lua`, o mesmo efeito vem do `*` no fim, que ali é um curinga.

## Estrutura

| Arquivo | O que é |
| ----- | ----- |
| [`h510-audio`](h510-audio) | Script principal (`aplicar` / `status` / `reset` / `detectar` / `desinstalar`) |
| [`exemplos/50-h510.conf`](exemplos/50-h510.conf) | Configuração gerada para WirePlumber 0.5+ |
| [`exemplos/50-h510-wp04.lua`](exemplos/50-h510-wp04.lua) | Configuração equivalente para WirePlumber 0.4 |
| [`exemplos/50-h510-antigo-wp04.lua`](exemplos/50-h510-antigo-wp04.lua) | Registro da primeira solução em `.lua` (anterior ao projeto) |
| [`docs/estudo.md`](docs/estudo.md) | Diagnóstico completo com as medições |
| [`docs/img/`](docs/img) | Prints e foto do headset usados neste README e no estudo, e a imagem de prévia do repositório (`social-preview.png`) |
| [`LICENSE`](LICENSE) | Licença do projeto (MIT) |

## Contribuindo

Testou com outro modelo de fone? Conte o resultado, mesmo que não tenha funcionado: é assim
que a lista de [modelos compatíveis](#modelos-e-outros-receptores) cresce.
[Abra uma *issue*](https://github.com/marciocorbolan/redragon-zeus-pro-h510-pro-linux-audio-fix/issues/new) com o nome do modelo e a saída de `h510-audio detectar`.

Correções no script ou na documentação podem ser enviadas por *pull request* (uma proposta de
alteração feita pelo GitHub). Para mudanças maiores, abra uma *issue* antes, para combinarmos
o caminho.

## Licença

Este projeto é distribuído sob a licença MIT: pode ser usado, copiado, modificado e
redistribuído livremente, desde que o aviso de copyright seja mantido. Não há garantia de
funcionamento. Veja o texto completo em [`LICENSE`](LICENSE).
