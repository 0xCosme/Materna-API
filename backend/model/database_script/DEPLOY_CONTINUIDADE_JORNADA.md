# Implantação da continuidade da jornada

## Pré-requisitos

Use MySQL com o esquema Materna atualizado, incluindo `encerrado` em
`tbl_jornada_doacao` e as relações `id_instituicao` e `id_jornada`. A migração
adiciona `id_execucao` aos vínculos e recria `procvincularetapadoadora`,
`procagendar`, `procatualizaragendamento` e `procdoadorainstituicao`; não remove
histórico nem modifica registros de `tbl_etapa`. Os vínculos existentes ficam
na execução 1.

## Diagnóstico antes da migração

Faça backup do banco e execute primeiro, em uma sessão de leitura, as consultas
iniciais de `scripts/migrate_continuidade_jornada.sql`. Revise cada etapa
repetível que também solicita documento ou agendamento com a instituição. A
migração deixa `is_repetivel` como está e permite agendamento em uma etapa
repetível quando ela estiver marcada como agendável. O status ativo ainda
impede duplicar uma solicitação pendente/aceita no mesmo vínculo. Revise também
as consultas de vínculos duplicados e de vínculos abertos em execuções antigas.
Essas consultas são diagnósticas e não alteram registros; a API passa a usar
somente a execução numericamente mais recente, sem apagar o histórico.

## Aplicação

Após a revisão e aprovação da configuração funcional, execute o arquivo
`scripts/migrate_continuidade_jornada.sql` integralmente em `db_tech_bridge_materna`.
Ele é repetível para criação dos procedimentos (DROP/CREATE), mas MySQL faz
commit implícito em DDL; mantenha o backup para recuperação. Não execute o
script de instalação completa em uma base existente.

Publique o backend e o mobile na mesma janela: a conclusão de ciclo agora exige
`ciclo_esperado` para evitar que um retry desconte o ciclo seguinte. Um mobile
antigo que não envie esse campo receberá HTTP 400 nessa operação. O vínculo
mantém `data_conclusao` nula enquanto houver ciclos restantes; a data só é
gravada no último ciclo, quando `encerrado` passa a verdadeiro.
Depois que a instituição encerra uma jornada, o próximo vínculo inicia uma
execução numerada nova, preservando os vínculos, documentos e agendamentos
anteriores. Vínculos ainda abertos em execuções antigas não são usados para
reconstruir o progresso da nova execução.

## Verificação pós-migração

Confirme com `SHOW CREATE PROCEDURE` para os quatro procedimentos acima. Repita as
consultas de diagnóstico e compare os resultados com o registro pré-migração.
Valide manualmente em uma base de teste: vínculo fora de ordem (deve falhar),
repetição do POST (deve retornar o vínculo ativo), documento recusado/aceito,
agendamento recusado/aceito em etapa repetível, repetição de agendamento
pendente (deve falhar sem criar duplicata), conclusão de todos os ciclos e uma
segunda execução da mesma jornada. A nova execução deve usar outro
`id_execucao`, aparecer como ativa no mobile e manter os vínculos da execução
anterior no banco. Inclua também o cenário em que existe um vínculo antigo aberto
na execução 1 e a execução 2 está encerrada: a API não deve mostrar a execução 1;
ao criar novo vínculo, deve iniciar a execução 3.

O arquivo `script.sql` instala os mesmos procedimentos na instalação nova.
`scripts/procidure_casdastro.sql` e `scripts/procidure_update.sql` também devem
ser mantidos com as definições correspondentes ao aplicar esses scripts
separadamente.

## Limite de validação

Não declare o banco atualizado até executar a migração no ambiente alvo,
confirmar as definições dos procedimentos e rodar o roteiro com dados de teste.
