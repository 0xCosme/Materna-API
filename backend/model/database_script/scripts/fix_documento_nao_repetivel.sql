-- Consulta de diagnostico legada. Nao execute UPDATE em massa: a regra de
-- repetibilidade deve ser confirmada por jornada/etapa com a instituicao.
SELECT id, id_jornada, ordem, titulo, is_repetivel,
       is_solicita_arquivo, is_agendavel
FROM tbl_etapa
WHERE is_repetivel = TRUE
  AND (is_solicita_arquivo = TRUE OR is_agendavel = TRUE)
ORDER BY id_jornada, ordem, id;
