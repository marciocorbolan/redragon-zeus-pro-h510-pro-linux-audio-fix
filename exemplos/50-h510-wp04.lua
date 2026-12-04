-- EXEMPLO: cópia do arquivo que o comando `h510-audio aplicar` cria sozinho quando o
-- WirePlumber é anterior à versão 0.5 (Ubuntu 24.04 LTS e anteriores). Serve só para consulta:
-- não é preciso copiar este arquivo, o script já faz isso. Faz os mesmos ajustes de
-- 50-h510.conf, só que no formato antigo (Lua), que o WirePlumber 0.5 ou mais novo ignora.
--
-- Onde o script grava: ~/.config/wireplumber/main.lua.d/50-h510.lua
--
-- Referência: gerado com o receptor do Redragon Zeus Pro (H510-PRO), que se apresenta ao Linux
-- com o nome "XiiSound Technology Corporation H510-PRO", o nome que aparece nas regras abaixo.
--
-- Como ler: cada regra tem duas partes. "matches" diz a qual dispositivo ela vale, pelo nome
-- com que o Linux o identifica; o * no fim faz o nome valer mesmo que o final dele mude.
-- "apply_properties" lista os ajustes aplicados a esse dispositivo. As linhas que começam com
-- -- são comentários e não alteram nada.

-- --- A partir daqui, o conteúdo é igual ao que o script gera (sem as três linhas iniciais). ---

-- Regra 1: vale para o receptor USB como um todo
table.insert(alsa_monitor.rules, {
  matches = { { { "device.name", "matches", "alsa_card.usb-XiiSound_Technology_Corporation_H510-PRO*" } } },
  apply_properties = {
    -- volume controlado pelo computador, e não pelo receptor
    ["api.alsa.soft-mixer"] = true,
    -- ignorar a faixa de volume (dB) impossível que o receptor informa
    ["api.alsa.ignore-dB"]  = true,
    -- perfil Estéreo analógico, e não o Estéreo digital (IEC958, nome técnico do S/PDIF:
    -- saída digital por cabo óptico ou coaxial que o fone não tem)
    ["device.profile"]      = "output:analog-stereo+input:mono-fallback",
  },
})

-- Regra 2: vale para a saída de som do fone
table.insert(alsa_monitor.rules, {
  matches = { { { "node.name", "matches", "alsa_output.usb-XiiSound_Technology_Corporation_H510-PRO*" } } },
  apply_properties = {
    -- não desligar o receptor quando o som para: evita estalo quando o som começa/para
    ["session.suspend-timeout-seconds"] = 0,
    -- mais folga no envio do som ao receptor: evita pipocos durante a reprodução
    ["api.alsa.headroom"] = 1024,
  },
})
