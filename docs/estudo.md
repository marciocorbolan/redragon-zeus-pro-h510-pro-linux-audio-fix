# Estudo: ruído e pipocos no H510-PRO via dongle USB no Linux

Registro do diagnóstico que deu origem ao projeto, na ordem em que foi feito, com as saídas
reais dos comandos. Começa pela primeira solução tentada, que parou de funcionar e levou à
necessidade de uma nova.

Você não precisa ler este estudo para usar a correção: para isso, basta o
[README](../README.md). Aqui está o porquê de cada ajuste. Os blocos cinza mostram o que os
comandos responderam no terminal; logo depois de cada um, o texto explica o que aquilo quer
dizer. Os prints mostram as mesmas informações como aparecem na tela.

## Ambiente do teste

| Item | Valor |
|---|---|
| Sistema | Ubuntu 26.04.1 LTS (GNOME, Wayland) |
| Kernel | 7.0.0-44-generic |
| PipeWire | 1.6.2 |
| WirePlumber | 0.5.13 |
| Headset | Redragon Zeus Pro, H510-PRO Wireless headset (dongle USB 2,4 GHz + Bluetooth) |
| Dongle | `040b:0897` Weltrend Semiconductor / XiiSound Technology Corporation |

Todo o diagnóstico foi feito com o Redragon Zeus Pro (H510-PRO), e todas as saídas de comando
deste estudo vêm dele. É o único modelo testado (veja
[Informações do dispositivo](#informações-do-dispositivo)).

**Termos usados ao longo do texto:**

- **Dongle:** o receptor USB sem fio que vem com o fone.
- **PipeWire:** o programa que, no Linux, leva o som dos aplicativos até o fone ou as caixas.
- **WirePlumber:** o programa que trabalha junto com o PipeWire e decide como cada dispositivo
  de som é usado (qual perfil, qual volume, qual é a saída padrão). É nele que a correção é
  configurada.
- **ALSA:** a parte do Linux que conversa diretamente com a placa de som (no caso, o dongle).

## Sintomas

- **Bluetooth:** som limpo.
- **Dongle USB no Linux:** chiado/ruído de fundo e, depois, pipocos no meio da música.
- **Dongle USB no Windows, no mesmo computador:** som limpo.

Como o mesmo fone e o mesmo dongle funcionam bem no Windows, o problema não é defeito do fone
nem interferência de rádio. Ele está no **dongle**, e não no fone: para o Linux, a "placa de
som" é o dongle, e o fone só recebe o som dele pelo ar. O dongle informa ao Linux uma faixa
de volume errada (seção 2), e o Linux ainda o trata de um jeito que não combina com ele
(seções 3 e 4). Pelo Bluetooth, que não passa pelo dongle, o som é limpo.

## 1. Primeira solução: funcionou por um tempo e depois parou

Quando o problema surgiu, a primeira solução veio de buscas que fiz na internet e em tópicos do
Reddit: nada claro e direto, apenas fragmentos inconclusivos. Juntando esses fragmentos, montei o
arquivo `~/.config/wireplumber/main.lua.d/50-h510.lua`
([`exemplos/50-h510-antigo-wp04.lua`](../exemplos/50-h510-antigo-wp04.lua)), que deixou o som
razoável, mas não durou muito tempo.

**Por que parou?** Investigando, descobri a causa. O WirePlumber é o programa que decide como o
Linux usa cada dispositivo de som. Até a versão 0.4, suas configurações eram escritas em
**Lua** (arquivos `.lua` em `main.lua.d/`), e é esse formato que aparece na maioria dos
tutoriais antigos. Na versão **0.5.0**, lançada em março de 2024, os desenvolvedores trocaram
esse formato por **SPA-JSON** (arquivos `.conf` em `wireplumber.conf.d/`), o mesmo já usado
pelo PipeWire, para unificar a configuração de todo o sistema de áudio. Os arquivos `.lua` de
configuração deixaram de ser lidos e não são convertidos automaticamente.

**Quando isso acontece no Ubuntu?** A troca chega junto com a versão do sistema:

| Ubuntu | WirePlumber | Formato lido |
|---|---|---|
| 24.04 LTS e anteriores | 0.4.x | `.lua` |
| 24.10 em diante (25.04, 25.10, 26.04 LTS…) | 0.5.x | `.conf` |

Ou seja, quem aplicou uma correção em `.lua` no Ubuntu 24.04 ou antes perde a correção ao
atualizar para qualquer versão a partir da 24.10, inclusive no salto direto de uma LTS para a
seguinte (24.04 → 26.04). Foi o que aconteceu comigo: atualizei o computador para o Ubuntu
26.04, que traz o WirePlumber 0.5.13, e o meu arquivo antigo continuava no lugar, só que
ignorado. O mesmo vale para outras distribuições em que o WirePlumber for atualizado para a
versão 0.5.x.

Nada apareceu na tela; só encontrei o aviso no registro do sistema:

```
$ journalctl --user -u wireplumber | grep -i lua
wireplumber: Old configuration file detected: ~/.config/wireplumber/main.lua.d/50-h510.lua
```

A mensagem, em inglês, quer dizer "arquivo de configuração antigo detectado": o WirePlumber
encontrou o arquivo, mas não o usa.

Para conferir a sua versão: `wireplumber --version`.

Referências: [guia oficial de migração da configuração 0.4 → 0.5](https://pipewire.pages.freedesktop.org/wireplumber/daemon/configuration/migration.html),
[motivação da troca de Lua para JSON (Collabora)](https://www.collabora.com/news-and-blog/blog/2022/10/27/from-lua-to-json-refactoring-wireplumber-configuration-system/),
[versões do pacote no Ubuntu (Launchpad)](https://launchpad.net/ubuntu/+source/wireplumber).

Com a primeira solução sem efeito e o ruído de volta, precisei partir para uma nova: entender
a causa a fundo (seções seguintes) e criar uma correção no formato atual. Depois de aplicada,
ela continua valendo com as atualizações do sistema e, se o formato mudar de novo, basta
aplicá-la outra vez: o script detecta a versão e grava no formato certo. Essa nova solução é o
script [`h510-audio`](../h510-audio) deste projeto.

## 2. O dongle informa uma faixa de volume impossível

O volume de um aparelho de som é medido em **decibéis (dB)**. Entre o volume mínimo e o máximo
de um fone comum há uma diferença de dezenas de dB. O dongle, porém, informa ao Linux uma faixa
minúscula. O comando `amixer` mostra o controle de volume interno do dongle (o "mixer de
hardware"):

```
$ amixer -c 2 scontents
Simple mixer control 'PCM',0
  Limits: Playback 0 - 100
  Front Left: Playback 0 [0%] [0.00dB] [on]
Simple mixer control 'PCM',1
  Limits: Playback 0 - 100
  Mono: Playback 80 [80%] [0.31dB] [on]
```

Como ler: `-c 2` é a placa de som número 2 (o dongle). `'PCM',0` é o volume do fone (canais
esquerdo e direito; aqui aparece só o esquerdo, `Front Left`) e `'PCM',1` é um segundo volume
de saída, de um canal só (`Mono`). Ele não é o microfone: o volume do microfone tem controles
próprios (`Mic Capture Volume`), omitidos deste trecho. Em cada linha, o
primeiro número é a posição do volume, entre colchetes vem a porcentagem e depois o valor em
dB que o dongle informa.

De 0% a 100%, o dongle diz variar só de 0,00 dB a 0,39 dB. O PipeWire acredita nesses números
para calcular o volume e acaba deixando o volume interno do dongle em posições erradas: no
teste, o volume do fone estava em **0%**, e o PipeWire compensava aumentando o som em outra
etapa. O resultado é ruído e chiado.

O `h510-audio detectar` usa essa mesma medida para reconhecer o problema em outros receptores:
faixa de menos de 1 dB entre o mínimo e o máximo.

**Correção:** três ajustes juntos.

- `api.alsa.ignore-dB = true`: o Linux ignora os valores em dB informados pelo dongle.
- `api.alsa.soft-mixer = true`: o volume passa a ser controlado só pelo computador (volume por
  software), sem mexer no volume interno do dongle.
- O volume interno do dongle fica fixo em 100%.

Conferência depois de aplicar (o `<id-do-device>` é o número do dongle na lista do
`wpctl status`):

```
$ wpctl inspect <id-do-device> | grep -E "soft-mixer|ignore-dB"
    api.alsa.ignore-dB = "true"
    api.alsa.soft-mixer = "true"
```

`"true"` (verdadeiro) nas duas linhas indica que os dois ajustes estão ativos.

## 3. Perfil digital (IEC958) selecionado no lugar do analógico

Um mesmo dispositivo de som pode funcionar de mais de um jeito, e cada jeito é um **perfil**.
Para este receptor, as Configurações de som oferecem dois:

- **Estéreo analógico:** o jeito normal de mandar som para um fone de ouvido.
- **Estéreo digital (IEC958):** IEC958 é o nome técnico do **S/PDIF**, uma saída digital que
  placas de som e home theaters têm para ligar aparelhos por cabo óptico ou coaxial. O fone
  não tem essa saída.

Por dentro, o Linux usa nomes técnicos para os perfis, como os da listagem abaixo. Nas
Configurações de som (Ubuntu 26.04), eles aparecem na lista "Dispositivo de saída" como
**"Saída analógica"** e **"Saída digital (S/PDIF)"**:

![Lista "Dispositivo de saída" aberta, com a saída analógica do H510-PRO marcada e a saída digital logo abaixo](img/som-lista-saidas.png)

Depois de voltar o áudio ao padrão, os pipocos apareceram. O dongle estava usando o perfil
**"Estéreo digital (IEC958)"** no lugar do analógico (resumo montado a partir do `wpctl`):

```
perfil 1 output:analog-stereo+input:mono-fallback   | prioridade: 6501
perfil 3 output:iec958-stereo+input:mono-fallback   | prioridade: 5501
ATIVO:   3 output:iec958-stereo+input:mono-fallback
```

Como ler: `analog-stereo` é o Estéreo analógico e `iec958-stereo` é o Estéreo digital. A
prioridade é a preferência do próprio sistema: quanto maior, mais ele prefere aquele perfil.
`ATIVO` é o perfil em uso.

Apesar da prioridade menor, o IEC958 estava em uso porque tinha ficado salvo como escolha do
usuário em `~/.local/state/wireplumber/default-profile`. Basta escolher a "Saída digital
(S/PDIF)" uma vez nas Configurações de som do GNOME para o perfil ficar salvo. A escolha salva
vence a prioridade.

**Por que o perfil digital existe, se o fone não tem S/PDIF?** O próprio dongle informa ao
Linux apenas uma saída estéreo e um microfone mono (`/proc/asound/cardN/stream0`):

```
Playback: Format: S16_LE  Channels: 2  Rates: 48000  Channel map: FL FR
Capture:  Format: S16_LE  Channels: 1  Rates: 48000, 16000  Channel map: MONO
```

Como ler: `Playback` é a saída de som (o fone), com 2 canais, esquerdo e direito (`FL FR`).
`Capture` é a entrada (o microfone), com 1 canal (`MONO`). Não há nada digital ali.

O perfil aparece por causa de uma regra genérica. O PipeWire testa uma lista padrão de perfis
em toda placa de som USB, entre eles o IEC958. No ALSA, o arquivo
`/usr/share/alsa/cards/USB-Audio.conf` faz a saída digital (`iec958`) de placas USB que ele
não conhece apontar para a mesma saída normal (`device 0`). O arquivo desliga esse perfil
(valor `999`) só para alguns headsets listados, com o comentário *"The below don't have digital
in/out"* ("os abaixo não têm entrada/saída digital"), e o H510-PRO não está na lista. Assim o
teste passa e o perfil aparece.

Na prática, o perfil digital manda o som para o mesmo canal USB do analógico, mas é tratado de
outro jeito pelo PipeWire (por exemplo, no controle de volume). Fixar o analógico foi uma das
mudanças feitas junto com as outras; não ficou comprovado que o perfil digital, sozinho,
causava os pipocos.

**Correção:**

- `device.profile = "output:analog-stereo+input:mono-fallback"`: a configuração define o
  Estéreo analógico como perfil do dongle.
- O script ativa esse perfil na hora (`wpctl set-profile`), substituindo a escolha que estava
  salva.

## 4. Pipocos no meio da música

Com o perfil analógico, ainda houve pipocos durante a reprodução. O som chega ao dongle em
pequenos blocos; se um bloco atrasa, o dongle fica sem som por um instante e ouve-se um pipoco.
Para ver se era isso, medi com a música tocando, usando o `pw-top`, que mostra em tempo real
como o PipeWire está processando cada som:

```
$ pw-top -b
S   ID  QUANT   RATE    WAIT    BUSY   W/Q   B/Q  ERR FORMAT           NAME
R   58   1024  48000 132,3us   8,8us  0,01  0,00    0    S16LE 2 48000 alsa_output.usb-XiiSound_...analog-stereo
R   96   1024  48000  60,1us  12,2us  0,00  0,00    0    F32LE 2 48000  + Google Chrome
```

Como ler: a primeira linha é o dongle e a segunda, o navegador tocando a música.

- `ERR = 0`: nenhuma falha de entrega (*xrun*), ou seja, o PipeWire nunca deixou o dongle sem
  som.
- `B/Q = 0,00`: o computador gastou quase nada do tempo disponível para preparar cada bloco;
  estava folgado.
- Também não apareceu nenhum erro de USB no registro do sistema (`journalctl -k`).

No terminal, o `pw-top` aparece assim (print de outro momento; a coluna `ERR` também ficou em 0):

![pw-top mostrando a linha do receptor, com a coluna ERR em 0](img/pw-top.png)

Logo, os pipocos não vinham de atraso no envio do som. Mesmo assim, por precaução, foram
aplicados dois ajustes:

- `session.suspend-timeout-seconds = 0`: o Linux deixa de desligar o dongle para economizar
  energia quando o som para, o que evita um estalo quando o som começa ou para.
- `api.alsa.headroom = 1024`: dá uma folga maior no envio dos blocos de som. Na prática, a
  folga fica em 1536: como o dongle atualiza a posição do som em blocos de 512, o PipeWire soma
  um bloco à folga configurada (confirmado no código do PipeWire 1.6.2).

Os pipocos **sumiram sozinhos** pouco depois, sem nenhuma mudança adicional. A hipótese mais
provável é que o dongle e a ligação sem fio com o fone tenham se ressincronizado depois das
várias reinicializações do som e trocas de perfil feitas durante os testes, mas isso **não
foi comprovado**.

## Hipóteses em aberto (se os pipocos voltarem)

1. **Hub USB:** no teste, o dongle estava ligado num hub USB 2.0 (GenesysLogic), junto com dois
   receptores sem fio de mouse e teclado. O dongle usa um padrão USB antigo e lento (USB 1.1,
   12 Mbit/s) e envia o som em fluxo contínuo, sem reenviar o que se perde. Num hub, ele divide
   com os outros receptores a mesma peça que converte o USB antigo para o mais novo (o
   *Transaction Translator*), e hubs simples podem perder pedaços do som nessa situação.
   **Teste:** ligar o dongle direto numa porta do computador.
2. **Forma de agendar o envio do som:** por padrão, o PipeWire usa um relógio próprio para
   decidir quando mandar cada bloco ao dongle. Com `api.alsa.disable-tsched = true`, ele passa
   a esperar o aviso da própria placa de som. É um ajuste comum para estalos em áudio USB
   quando o `pw-top` não mostra falhas (`ERR = 0`), como neste caso. Esse ajuste também tira
   o bloco extra de folga: ela cai de 1536 para 1024.
   **Teste:** siga o item 3 de [Se os pipocos continuarem](../README.md#se-os-pipocos-continuarem)
   no README, que mostra como aplicar, conferir com `h510-audio status` e desfazer.

## Informações do dispositivo

Todo o diagnóstico e todos os ajustes deste estudo foram feitos com o
[**Redragon Zeus Pro (H510-PRO)**](https://www.redragon.com.br/zeus-pro). Ele é a referência
das saídas de comando mostradas aqui e o único modelo testado. Outros modelos feitos sobre o
mesmo projeto, como o [**Redragon Zeus X RGB**](https://www.redragon.com.br/zeus-x-rgb), podem
ser compatíveis, mas não foram testados (veja
[Modelos e outros receptores](../README.md#modelos-e-outros-receptores) no README).

Detalhes técnicos que o dongle do Zeus Pro (H510-PRO) informa ao Linux, para referência. O
bloco abaixo é um trecho da saída: ficaram de fora a porta USB no fim da primeira linha e as
linhas de estado (`Status`, `Interface`, `Altset`, `Packet Size`, `Momentary freq`) e de mapa
de canais (`Channel map`):

```
$ cat /proc/asound/card2/stream0
XiiSound Technology Corporation H510-PRO Wireless headset : USB Audio

Playback:
  Format: S16_LE
  Channels: 2
  Endpoint: 0x02 (2 OUT) (ADAPTIVE)
  Rates: 48000
  Bits: 16

Capture:
  Format: S16_LE
  Channels: 1
  Endpoint: 0x82 (2 IN) (ADAPTIVE)
  Rates: 48000, 16000
```

Em resumo: a saída para o fone é estéreo, com qualidade fixa de 48 kHz e 16 bits (a mesma de
vídeos e da maioria das músicas digitais). O microfone é mono e aceita 48 kHz ou 16 kHz.
`ADAPTIVE` quer dizer que o dongle acompanha o ritmo do computador, em vez de impor o seu.
