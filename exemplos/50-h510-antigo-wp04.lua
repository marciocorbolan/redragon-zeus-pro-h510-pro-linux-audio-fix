-- REGISTRO HISTÓRICO: não use este arquivo. Para corrigir o som, rode `h510-audio aplicar`.
--
-- Esta é a primeira solução para o Redragon Zeus Pro (H510-PRO), montada antes deste projeto a
-- partir de dicas encontradas na internet. Ficava em
-- ~/.config/wireplumber/main.lua.d/50-h510.lua e funcionou no WirePlumber 0.4 (Ubuntu 24.04 LTS
-- e anteriores). Depois da atualização para o WirePlumber 0.5, o arquivo
-- continuou no lugar, mas passou a ser ignorado sem nenhum aviso na tela. A história completa
-- está em docs/estudo.md, seção 1.
--
-- O que ela fazia: só os dois ajustes de volume (os mesmos da Regra 1 do script atual).
-- O que não tinha, comparando com o script atual:
--   - o perfil Estéreo analógico fixo;
--   - os ajustes contra pipocos (receptor sempre ligado e mais folga no envio do som);
--   - a busca do receptor por nome com curinga: aqui o nome tinha de ser exatamente igual
--     ("equals"), então qualquer mudança no final do nome desfazia a regra.

-- Regra: vale para o receptor USB, pelo nome exato com que o Linux o identifica
rule = {
  matches = {
    {
      { "device.name", "equals", "alsa_card.usb-XiiSound_Technology_Corporation_H510-PRO_Wireless_headset-00" },
    },
  },
  apply_properties = {
    -- volume controlado pelo computador, e não pelo receptor
    ["api.alsa.soft-mixer"] = true,
    -- ignorar a faixa de volume (dB) impossível que o receptor informa
    ["api.alsa.ignore-dB"] = true,
  },
}

-- Acrescenta a regra à lista de regras do WirePlumber
table.insert(alsa_monitor.rules, rule)
