/*Grupo 14 - TP 13; Carolina Guedelha, nº 64126; Maria Gonçalves, nº 64159; Viviana Lourenço, nº 64165*/

SET search_path TO bd014_schema, public;

/*
----------------------------------------------------------------------------------------
                                    Query 01
----------------------------------------------------------------------------------------
Objetivo: 2 tabelas
   Top 100 músicas com mais reproduções mundial
    nome da música + artista correspondente + qtd de reproduções
   Top 10 músicas do utilizador mais ouvidas
    nome da musica + artista correspondente + qtd de reproduções
*/

/* Query 01.1: Top 100 Global

Esta query retorna o ranking das 100 músicas mais reproduzidas. 
Ela seleciona o nome da música, o artista e a quantidade de reproduções, fazendo junções (JOIN) entre as tabelas musica, reproducao, artista_musica e artista. 
Depois agrupa (GROUP BY) por música e artista para contar corretamente as reproduções, ordena (ORDER BY) em ordem decrescente de popularidade e limita o resultado às 100 primeiras posições.
*/
SELECT m.nome_musica, a.nome_artista, COUNT(r.id_reproducao) AS qtd_reproducoes
FROM musica m
JOIN reproducao r ON m.id_musica = r.id_musica
JOIN artista_musica p ON m.id_musica = p.id_musica
JOIN artista a ON p.id_artista = a.id_artista
GROUP BY m.nome_musica, a.nome_artista
ORDER BY qtd_reproducoes DESC
LIMIT 100;

/* Query 01.2: Top 10 de um utilizador (sem mostrar o utilizador)

Esta query retorna o Top 10 das músicas mais reproduz por um utilizador.
Ela seleciona o nome da música, o artista e a quantidade de execuções, realizando junções (JOIN) entre as tabelas musica, reproducao, artista_musica e artista.
Em seguida, os resultados são agrupados (GROUP BY) por música e artista para contar corretamente as reproduções, ordenados em ordem decrescente de popularidade (ORDER BY) e limitados às 10 primeiras posições (LIMIT 10).
*/
SELECT m.nome_musica, a.nome_artista, COUNT(r.id_reproducao) AS qtd_reproducoes
FROM musica m
JOIN reproducao r ON m.id_musica = r.id_musica
JOIN artista_musica p ON m.id_musica = p.id_musica
JOIN artista a ON p.id_artista = a.id_artista
GROUP BY m.nome_musica, a.nome_artista
ORDER BY qtd_reproducoes DESC
LIMIT 10;

/*
----------------------------------------------------------------------------------------
                                    Query 02
----------------------------------------------------------------------------------------
Objetivo: playlists por utilizador com número de músicas
Formato da tabela: Nome utilizador + qtd playlists + lista com nome de playlists + total de musicas por playlist

Esta query retorna, para cada utilizador, um resumo das suas playlists. 
Seleciona o nome do utilizador, a quantidade de playlists distintas que ele possui, uma lista agregada com os nomes dessas playlists (ordenados alfabeticamente), e outra lista que mostra cada playlist acompanhada do total de músicas que contém. 
Para isso, junta a tabela utilizador com playlist, e usa uma subquery (sub) que conta quantas músicas existem em cada playlist na tabela playlist musica.
O LEFT JOIN garante que mesmo playlists sem músicas apareçam no resultado.
Por fim, o GROUP BY por utilizador permite consolidar todas as informações em uma única linha por utilizador.
*/
SELECT 
    u.nome_utilizador,
    COUNT(DISTINCT p.id_playlist) AS qtd_playlists,
    STRING_AGG(DISTINCT p.nome_playlist, ', ' ORDER BY p.nome_playlist) AS lista_playlists,
    STRING_AGG(
        p.nome_playlist || ' (' || COALESCE(sub.total_musicas, 0) || ' músicas)', 
        '; '
    ) AS total_musicas_por_playlist
FROM utilizador u
JOIN utilizador_playlist pt 
    ON u.id_utilizador = pt.id_utilizador
JOIN playlist p 
    ON pt.id_playlist = p.id_playlist
LEFT JOIN (
    SELECT c.id_playlist, COUNT(c.id_musica) AS total_musicas
    FROM playlist_musica c
    GROUP BY c.id_playlist
) sub 
    ON p.id_playlist = sub.id_playlist
GROUP BY u.nome_utilizador;


/*
----------------------------------------------------------------------------------------
                                    Query 03
----------------------------------------------------------------------------------------
Objetivo: Histórico detalhado de reproduções
Formato da tabela: nome do utilizador + histórico de musicas + artista correspondente + data de reprodução + hora de reprodução

Esta query retorna o histórico de reproduções de músicas, listando o nome do utilizador, o título da música, o artista, a data e a hora em que cada reprodução ocorreu. 
Para isso, junta a tabela reproducao com utilizador, musica, artista_musica e artista, de modo a relacionar cada reprodução com o respetivo utilizador, música e artista. 
As funções DATE() e TIME() são usadas para separar a data e a hora do campo data_hora. 
Por fim, os resultados são ordenados em ordem decrescente de data e hora, mostrando primeiro as reproduções mais recentes.
*/
SELECT u.nome_utilizador, m.nome_musica AS musica, a.nome_artista, CAST(r.data_hora AS DATE) AS data_reproducao, CAST(r.data_hora AS TIME) AS hora_reproducao
FROM reproducao r
JOIN utilizador u ON r.id_utilizador = u.id_utilizador
JOIN musica m ON r.id_musica = m.id_musica
JOIN artista_musica p ON p.id_musica = m.id_musica
JOIN artista a ON p.id_artista = a.id_artista
ORDER BY r.data_hora DESC;


/*
----------------------------------------------------------------------------------------
                                    Query 04
----------------------------------------------------------------------------------------
Objetivo: Letra de uma música
Formato da tabela: nome da musica + artista correspondente + duração da música + lyrics

Esta query retorna os detalhes de uma música específica, identificada pelo parâmetro id_musica. 
Ela seleciona o título da música, o nome do artista, a duração da faixa e o campo campo com a letra da música (lyrics). 
Para isso, junta a tabela musica com artista_musica e artista, de modo a relacionar cada música com o(s) artista(s) que a cria(ram).
O uso do parâmetro ILIKE '%nome da música%' permite filtrar dinamicamente a música desejada, tornando a consulta reutilizável em diferentes contextos (por exemplo, numa aplicação).
*/
SELECT m.nome_musica AS musica, a.nome_artista AS artista, m.duracao AS duracao_musica, m.letra AS lyrics
FROM musica m
JOIN artista_musica p ON m.id_musica = p.id_musica
JOIN artista a ON p.id_artista = a.id_artista
WHERE m.nome_musica ILIKE '%Whispers in the Wind%';


/*
----------------------------------------------------------------------------------------
                                    Query 05
----------------------------------------------------------------------------------------
Objetivo: Top 10 artistas com maior crescimento percentual de reproduções comparado com o século passado
Formato da tabela: nome_artista + reproducoes_seculo_anterior	reproducoes_neste_seculo	crescimento_percentual

Esta query serve para descobrir quais são os artistas que tiveram maior crescimento percentual de reproduções 
entre dois períodos de tempo diferentes, o século anterior que inclui as reproduções feitas entre 125 e 25 anos 
atrás e o século atual, ou seja, as reproduções dos últimos 25 anos. 
Primeiro, é criada uma tabela temporária onde se contam COUNT(*) as reproduções de cada artista em cada um desses períodos.
Fazemos LEFT JOIN de artista com artista_musica, musica e reproducao para garntir que aparecem 10 linhas mesmo que sem reproduções.
Depois, calculamos o crescimento percentual comparando os esses dois valores, quando não há reproduções no século 
anterior consideramos que houve 100% de crescimento.
Por fim, filtramos os artistas que tiveram mais reproduções neste século do que no anterior, para ver o crescimento
e depois os resultados são ordenados pelo maior crescimento percentual, usamos o LIMIT para mostrar o top 10, 
para ver que artistas tiveram um maior aumento das suas reproduções.
*/
WITH reproducoes_por_artista AS (
    SELECT a.nome_artista,
        COUNT(*) FILTER (
            WHERE r.data_hora >= CURRENT_DATE - INTERVAL '125 years'
              AND r.data_hora < CURRENT_DATE - INTERVAL '25 years'
        ) AS reproducoes_seculo_anterior,
        COUNT(*) FILTER (
            WHERE r.data_hora >= CURRENT_DATE - INTERVAL '25 years'
        ) AS reproducoes_neste_seculo
    FROM artista a
    LEFT JOIN artista_musica am ON a.id_artista = am.id_artista
    LEFT JOIN musica m ON am.id_musica = m.id_musica
    LEFT JOIN reproducao r ON m.id_musica = r.id_musica
    GROUP BY a.nome_artista
)
SELECT nome_artista, reproducoes_seculo_anterior, reproducoes_neste_seculo,
    ROUND(
		CASE 
		    WHEN reproducoes_seculo_anterior = 0 THEN 100.0
		    ELSE ( (reproducoes_neste_seculo - reproducoes_seculo_anterior) * 100.0 / reproducoes_seculo_anterior )
		END, 2
    ) AS crescimento_percentual
FROM reproducoes_por_artista
WHERE reproducoes_neste_seculo > reproducoes_seculo_anterior
ORDER BY crescimento_percentual DESC
LIMIT 10;


/*
----------------------------------------------------------------------------------------
                                    Query 06
----------------------------------------------------------------------------------------
Objetivo: Identificar músicas que devem ser apagadas da base de dados por estarem:
    1. Lançadas há 10 anos ou mais
    2. Sem qualquer reprodução registada
    3. Sem nenhum like associado
Formato da tabela:
Se não aparecer nenhuma linha, significa que a música não será apagada — ou porque tem reproduções/likes, ou porque foi lançada há menos de 10 anos.
Se aparecer as informações todas, a música será apagada
*/
SELECT m.nome_musica, COUNT(DISTINCT r.id_reproducao) AS total_reproducoes, COUNT(DISTINCT l.id_utilizador) AS total_likes, m.ano_lancamento
FROM musica m
LEFT JOIN reproducao r ON m.id_musica = r.id_musica
LEFT JOIN likes l ON m.id_musica = l.id_musica
GROUP BY m.nome_musica, m.ano_lancamento
ORDER BY total_reproducoes DESC, total_likes DESC;


/*
----------------------------------------------------------------------------------------
                                    Query 07
----------------------------------------------------------------------------------------
Objetivo: Recomendações personalizadas de músicas, artistas e albúns próprias para subscrições premium
Formato da tabela: nome do utilizador + plano de subscrição + música recomendada + artista recomendado + album recomendado + data de recomendação

Esta query retorna as recomendações de músicas feitas a utilizadores com plano de subscrição 'premium'.
Ela seleciona o nome do utilizador, o tipo de conta, a música recomendada, o artista e o álbum correspondentes, bem como a data em que a recomendação foi feita.
Para isso, junta as tabelas utilizador, utilizador_subscricao, recomendacoes, recomendacoes_musica, musica, artista_musica, artista, musica_album e album, de modo a relacionar cada recomendação com os respetivos detalhes musicais e de subscrição.
O filtro WHERE garante que apenas utilizadores com tipo de conta 'premium' sejam considerados.
(Nota: o tipo de conta está diretamente na tabela utilizador, não na subscrição.)
Por fim, os resultados podem ser ordenados pelo nome do utilizador e, dentro de cada utilizador, pela data da recomendação em ordem decrescente, mostrando primeiro as recomendações mais recentes. (Esta ordenação só acontece se for explicitamente adicionada à query com ORDER BY.)
*/
SELECT u.nome_utilizador, u.tipo_conta, m.nome_musica, COALESCE(a.nome_artista, 'Artista desconhecido') AS artista_recomendado, COALESCE(al.nome_album, 'Álbum desconhecido') AS album_recomendado, r.data_seguido
FROM utilizador u
JOIN utilizador_recomendacoes ur ON ur.id_utilizador = u.id_utilizador
JOIN recomendacoes r ON r.id_recomendacao = ur.id_recomendacao
JOIN recomendacoes_musica rm ON rm.id_recomendacao = r.id_recomendacao
JOIN musica m ON m.id_musica = rm.id_musica
LEFT JOIN artista_musica am ON am.id_musica = m.id_musica
LEFT JOIN artista a ON a.id_artista = am.id_artista
LEFT JOIN musica_album ma ON ma.id_musica = m.id_musica
LEFT JOIN album al ON al.id_album = ma.id_album
ORDER BY u.nome_utilizador, r.data_seguido DESC;


/*
----------------------------------------------------------------------------------------
                                    Query 08
----------------------------------------------------------------------------------------
Objetivo: Evolução de gosto musical ao longo do tempo
Formato da tabela: mês + género mais ouvido nesse mês + artista mais ouvido nesse mês + música mais ouvida nesse mês

Esta query gera um resumo mensal do consumo musical, identificando o género, o artista e a música mais ouvidos em cada mês.
Primeiro, a CTE "base" agrega as reproduções por mês, género, artista e música.
Em seguida, as CTEs "top_genero", "top_artista" e "top_musica" calculam, respetivamente, o género, o artista e a música mais reproduzidos em cada mês, atribuindo uma numeração (ROW_NUMBER) ordenada pela quantidade de reproduções. 
Na query final, são selecionados apenas os primeiros colocados (rn = 1) de cada categoria, resultando numa tabela que mostra, mês a mês, qual foi o género mais ouvido, o artista mais ouvido e a música mais ouvida.
O resultado é ordenado cronologicamente pelo mês.
*/
WITH base AS (
    SELECT DATE_TRUNC('month', r.data_hora) AS mes, g.genero_musical, a.nome_artista, m.nome_musica, COUNT(*) AS qtd_reproducoes
    FROM reproducao r
    JOIN musica m ON r.id_musica = m.id_musica
    JOIN artista_musica am ON m.id_musica = am.id_musica
    JOIN artista a ON am.id_artista = a.id_artista
    JOIN musica_genero mg ON m.id_musica = mg.id_musica
    JOIN genero g ON mg.id_genero = g.id_genero
    GROUP BY mes, g.genero_musical, a.nome_artista, m.nome_musica
),
top_genero AS (
    SELECT mes, genero_musical, qtd_reproducoes, ROW_NUMBER() OVER (PARTITION BY mes ORDER BY qtd_reproducoes DESC) AS rn
    FROM (
        SELECT mes, genero_musical, SUM(qtd_reproducoes) AS qtd_reproducoes
        FROM base
        GROUP BY mes, genero_musical
    ) t
),
top_artista AS (
    SELECT mes, nome_artista, qtd_reproducoes, ROW_NUMBER() OVER (PARTITION BY mes ORDER BY qtd_reproducoes DESC) AS rn
    FROM (
        SELECT mes, nome_artista, SUM(qtd_reproducoes) AS qtd_reproducoes
        FROM base
        GROUP BY mes, nome_artista
    ) t
),
top_musica AS (
    SELECT mes, nome_musica, qtd_reproducoes, ROW_NUMBER() OVER (PARTITION BY mes ORDER BY qtd_reproducoes DESC) AS rn
    FROM (
        SELECT mes, nome_musica, SUM(qtd_reproducoes) AS qtd_reproducoes
        FROM base
        GROUP BY mes, nome_musica
    ) t
)
SELECT tg.mes, tg.genero_musical AS genero_mais_ouvido, ta.nome_artista AS artista_mais_ouvido, tm.nome_musica AS musica_mais_ouvida
FROM top_genero tg
JOIN top_artista ta ON tg.mes = ta.mes AND ta.rn = 1
JOIN top_musica tm ON tg.mes = tm.mes AND tm.rn = 1
WHERE tg.rn = 1
ORDER BY tg.mes;


/*
----------------------------------------------------------------------------------------
                                    Query 09
----------------------------------------------------------------------------------------
Objetivo: Músicas mais e menos ouvidas de artistas que normalmente ouvem
Formato da tabela: nome do utilizador + nome do artista + musica mais ouvida desse artista + música menos ouvida desse artista

Esta query retorna, para cada utilizador e artista, a música mais ouvida e a música menos ouvida. 
Primeiro, a CTE "base" agrega as reproduções por utilizador, artista e música, contando quantas vezes cada faixa foi reproduzida.
Em seguida, a CTE "mais_ouvida" utiliza a função ROW_NUMBER para identificar, dentro de cada combinação de utilizador e artista, a música com maior número de reproduções (rn = 1). 
De forma análoga, a CTE "menos_ouvida" identifica a música com menor número de reproduções (rn = 1). 
Na query final, juntam-se estas duas CTEs e a tabela utilizador para exibir o nome do utilizador, o artista, a música mais ouvida e a música menos ouvida.
O resultado é ordenado pelo nome do utilizador e pelo nome do artista.
*/
WITH base AS (
    SELECT u.id_utilizador, a.id_artista, a.nome_artista, m.id_musica, m.nome_musica,
           COUNT(r.id_reproducao) AS qtd_reproducoes
    FROM reproducao r
    JOIN utilizador u ON r.id_utilizador = u.id_utilizador
    JOIN musica m ON r.id_musica = m.id_musica
    JOIN artista_musica p ON m.id_musica = p.id_musica
    JOIN artista a ON p.id_artista = a.id_artista
    GROUP BY u.id_utilizador, a.id_artista, a.nome_artista, m.id_musica, m.nome_musica
),
mais_ouvida AS (
    SELECT id_utilizador, id_artista, nome_artista, nome_musica AS musica_mais_ouvida, qtd_reproducoes,
           ROW_NUMBER() OVER (PARTITION BY id_utilizador, id_artista ORDER BY qtd_reproducoes DESC) AS rn
    FROM base
),
menos_ouvida AS (
    SELECT id_utilizador, id_artista, nome_artista, nome_musica AS musica_menos_ouvida, qtd_reproducoes,
           ROW_NUMBER() OVER (PARTITION BY id_utilizador, id_artista ORDER BY qtd_reproducoes ASC) AS rn
    FROM base
)
SELECT u.nome_utilizador, mo.nome_artista, mo.musica_mais_ouvida, lo.musica_menos_ouvida
FROM mais_ouvida mo
JOIN menos_ouvida lo ON mo.id_utilizador = lo.id_utilizador AND mo.id_artista = lo.id_artista
JOIN utilizador u ON u.id_utilizador = mo.id_utilizador
WHERE mo.rn = 1 AND lo.rn = 1
ORDER BY u.nome_utilizador, mo.nome_artista;


/*
----------------------------------------------------------------------------------------
                                    Query 10
----------------------------------------------------------------------------------------
Objetivo: Últimos 5 álbuns e 5 singles lançados
Formato da tabela: data de hoje + últimos albuns lançados + últimos singles lançados

Esta query apresenta, numa única linha, os cinco álbuns e os cinco singles mais recentes juntamente com a data atual.  
Primeiro, a CTE "top_albuns" seleciona os cinco álbuns mais recentes com base no ano de lançamento.  
Depois, a CTE "top_singles" seleciona os cinco singles mais recentes que não pertencem a nenhum álbum.  
Na query final, é utilizada a função STRING_AGG para concatenar os nomes e respetivos anos de lançamento em listas, uma para álbuns e outra para singles.  
O resultado devolve três colunas: a data de hoje, a lista dos últimos álbuns e a lista dos últimos singles, cada um acompanhado do seu ano de lançamento.  
*/
WITH top_albuns AS (
    SELECT 
        nome_album,
        ano_lancamento
    FROM album
    ORDER BY ano_lancamento DESC
    LIMIT 5
),
top_singles AS (
    SELECT 
        m.nome_musica,
        m.ano_lancamento
    FROM musica m
    LEFT JOIN musica_album ma ON m.id_musica = ma.id_musica
    WHERE ma.id_album IS NULL
    ORDER BY m.ano_lancamento DESC
    LIMIT 5
)
SELECT 
    CURRENT_DATE AS data_hoje,
    STRING_AGG(ta.nome_album || ' (' || ta.ano_lancamento || ')', ', ') AS ultimos_albuns,
    STRING_AGG(ts.nome_musica || ' (' || ts.ano_lancamento || ')', ', ') AS ultimos_singles
FROM top_albuns ta
FULL JOIN top_singles ts ON TRUE;


/*
----------------------------------------------------------------------------------------
                                    Query 11
----------------------------------------------------------------------------------------
Objetivo: Estatísticas de géneros musicais por região
Formato da tabela: pais de origem + artista mais ouvido + género correspondente a esse artista

Esta query identifica, para cada país de origem dos artistas, qual é o artista mais ouvido e o género musical correspondente.
Primeiro, a CTE "base" agrega as reproduções por país, artista e género, contando quantas vezes as músicas de cada artista foram reproduzidas. 
Depois, a CTE "ranking" utiliza a função ROW_NUMBER para ordenar os artistas dentro de cada país pela quantidade de reproduções, atribuindo a posição 1 ao mais ouvido. 
Na query final, são selecionados apenas os artistas com rn = 1, ou seja, o mais ouvido em cada país, juntamente com o género associado.
O resultado é ordenado alfabeticamente pelo país de origem.
*/
WITH base AS (
    SELECT a.pais AS pais_origem, a.id_artista, a.nome_artista, g.genero_musical, COUNT(r.id_utilizador) AS qtd_reproducoes
    FROM reproducao r
    JOIN musica m ON r.id_musica = m.id_musica
    JOIN artista_musica am ON m.id_musica = am.id_musica
    JOIN artista a ON am.id_artista = a.id_artista
    JOIN musica_genero mg ON m.id_musica = mg.id_musica
    JOIN genero g ON mg.id_genero = g.id_genero
    GROUP BY a.pais, a.id_artista, a.nome_artista, g.genero_musical
),
ranking AS (
    SELECT pais_origem, nome_artista, genero_musical, qtd_reproducoes, ROW_NUMBER() OVER (PARTITION BY pais_origem ORDER BY qtd_reproducoes DESC) AS rn
    FROM base
)
SELECT pais_origem, nome_artista AS artista_mais_ouvido, genero_musical AS genero_correspondente
FROM ranking
WHERE rn = 1
ORDER BY pais_origem;


/*
----------------------------------------------------------------------------------------
                                    Query 12
----------------------------------------------------------------------------------------
Objetivo: Dados de subscrição e de pagamentos
Formato das tabelas: 
utilizador = id do tulizador + nome do utilizador
subscricao: id da subscricao + id do utilizador	+ plano de subscricao + inicio da subscricao + final da subscricao
meio_pagamento: id do meio de pagamento + tipo de pagamento
pagamento: id do pagamento + id do utilizador + id da subscricao + id do meio de pagamento + data do pagamento
Formato da tabela final: nome do utilizador + plano de subscrição + inicio de subscrição (premium/grátis) + fim de subscrição + tipo de pagamento + data de pagamento

Esta query retorna informações sobre os utilizadores e as suas subscrições, incluindo detalhes de pagamento quando disponíveis.~
Ela seleciona o nome do utilizador, o tipo de conta (que representa o plano de subscrição), a data de início e fim da subscrição, o tipo de meio de pagamento e a data do pagamento.
Para isso, junta as tabelas utilizador, pagamento, subscricao e meio_pagamento. A JOIN entre utilizador e pagamento permite aceder às subscrições associadas e aos respetivos pagamentos, enquanto a LEFT JOIN com meio_pagamento garante que mesmo pagamentos sem meio registado ainda aparecem no resultado.
Assim, a consulta fornece uma visão completa das subscrições e dos respetivos pagamentos, incluindo o plano de cada utilizador através do campo tipo_conta.
*/
UPDATE subscricao s
SET final_subscricao = p.data_pagamento
FROM pagamento p
JOIN utilizador u ON p.id_utilizador = u.id_utilizador
WHERE s.id_subscricao = p.id_subscricao AND u.tipo_conta = 'premium' AND p.data_pagamento >= s.inicio_subscricao;


UPDATE subscricao
SET final_subscricao = '2025-12-31'
WHERE id_subscricao IN (
    SELECT p.id_subscricao
    FROM pagamento p
    JOIN meio_pagamento mp ON p.id_meio_pagamento = mp.id_meio_pagamento
    WHERE mp.tipo_pagamento = 'Cartão'
);

SELECT u.nome_utilizador, u.tipo_conta AS plano_subscricao, s.inicio_subscricao, s.final_subscricao, mp.tipo_pagamento, p.data_pagamento
FROM utilizador u
JOIN pagamento p ON u.id_utilizador = p.id_utilizador
JOIN subscricao s ON p.id_subscricao = s.id_subscricao
LEFT JOIN meio_pagamento mp ON p.id_meio_pagamento = mp.id_meio_pagamento;


/*
----------------------------------------------------------------------------------------
                                    Query 13
----------------------------------------------------------------------------------------
Objetivo: View de pagamento a artistas
Formato da tabela: artista + preço a pagar-lhe

Esta instrução cria uma VIEW chamada View_pagamento_artistas que resume os pagamentos aos artistas com base no número de reproduções das suas músicas. 
A query junta as tabelas musica, reproducao, artista_musica e artista para relacionar cada reprodução com o respetivo artista.
Para cada artista, conta o total de reproduções (COUNT) e calcula o valor a receber multiplicando esse total por 0.005 euros (assumindo que cada reprodução gera meio cêntimo de receita).
O resultado mostra o id do artista, o nome do artista, o total de reproduções e o pagamento total em euros. 
Assim, a view funciona como um relatório consolidado de royalties por artista.
*/
SELECT  a.id_artista,  a.nome_artista, COUNT(r.id_reproducao) AS total_reproducoes, COUNT(r.id_reproducao) * 0.005 AS pagamento_total_euros
FROM musica m
JOIN reproducao r ON m.id_musica = r.id_musica
JOIN artista_musica p ON m.id_musica = p.id_musica
JOIN artista a ON p.id_artista = a.id_artista
GROUP BY a.id_artista, a.nome_artista;


/*
----------------------------------------------------------------------------------------
                                    Query 14
----------------------------------------------------------------------------------------
Objetivo: Dispositivos mais usados para reproduções
Formato da tabela: nome do utilizador + dispositivo com maior nº de reproduções + nº de reproduções

Esta query identifica, para cada utilizador, qual é o dispositivo mais utilizado para reproduz_musicair músicas.  
Na CTE "ranking", são contadas as reproduções por utilizador e por dispositivo, e a função ROW_NUMBER atribui uma numeração ordenada pela quantidade de reproduções (da maior para a menor) dentro de cada utilizador.  
Na query final, são selecionados apenas os registos com rk = 1, ou seja, o dispositivo mais usado por cada utilizador, juntamente com o número total de reproduções nesse dispositivo.
*/
WITH ranking AS (
  SELECT u.nome_utilizador, r.dispositivo, COUNT(*) AS qtd_reproducoes, ROW_NUMBER() OVER (PARTITION BY u.nome_utilizador ORDER BY COUNT(*) DESC) AS rk
  FROM reproducao r
  JOIN utilizador u ON r.id_utilizador = u.id_utilizador
  GROUP BY u.nome_utilizador, r.dispositivo
)
SELECT nome_utilizador, dispositivo, qtd_reproducoes
FROM ranking
WHERE rk = 1;


/*
----------------------------------------------------------------------------------------
                                    Query 15
----------------------------------------------------------------------------------------
Objetivo: Listar músicas que já não são ouvidas há mais de 6 meses, ou seja, músicas "esquecidas" pelo utilizador
Formato da tabela: nome da música + artista + última reprodução

Esta query identifica músicas que não foram reproduzidas nos últimos seis meses.
Para isso, junta as tabelas musica, reproducao, artista_musica e artista, de forma a relacionar cada música com os seus artistas e respetivas execuções.
Em seguida, utiliza a função de agregação MAX(r.data_hora) para determinar a última vez que cada música foi tocada, agrupando os resultados por nome da música e do artista.
O filtro HAVING garante que apenas são incluídas as músicas cuja última reprodução ocorreu há mais de seis meses em relação à data atual.
Finalmente, a cláusula ORDER BY organiza os resultados pela data da última reprodução em ordem crescente, permitindo que as músicas esquecidas há mais tempo apareçam primeiro na lista.
*/
SELECT m.nome_musica, a.nome_artista, MAX(r.data_hora) AS ultima_reproducao
FROM musica m
JOIN reproducao r ON m.id_musica = r.id_musica
JOIN artista_musica p ON m.id_musica = p.id_musica
JOIN artista a ON p.id_artista = a.id_artista
GROUP BY m.nome_musica, a.nome_artista
HAVING MAX(r.data_hora) < NOW() - INTERVAL '6 months'
ORDER BY ultima_reproducao ASC;


/*
----------------------------------------------------------------------------------------
                                    Query 16
----------------------------------------------------------------------------------------
Objetivo: Descobrir artistas que mais colaboraram entre si (músicas com mais de um artista)
Formato da tabela: artista 1 + artista 2 + nº de músicas em conjunto

Esta query identifica as parcerias (colaborações) entre artistas, mostrando os pares de artistas que mais vezes participaram juntos em músicas.
Para isso, a tabela artista_musica é auto-junta (p1 e p2) com a condição de que ambos os artistas tenham em artista_musica a mesma música, 
mas garantindo que p1.id_artista < p2.id_artista para evitar duplicações (ex.: "artista A, artista B" e "artista B, artista A"). 
Depois, junta-se com a tabela artista para obter os nomes correspondentes dos artistas. 
O COUNT(*) contabiliza quantas músicas cada par de artistas tem em comum. 
O GROUP BY agrupa por par de artistas, e o ORDER BY organiza os resultados em ordem decrescente de colaborações.
Por fim, o LIMIT 10 devolve apenas os 10 pares de artistas com mais colaborações.
*/
WITH musica_random AS (
    SELECT id_musica
    FROM musica
    ORDER BY RANDOM()
    LIMIT 1
),
artistas_random AS (
    SELECT id_artista
    FROM artista
    ORDER BY RANDOM()
    LIMIT 2
)

INSERT INTO artista_musica (id_musica, id_artista)
SELECT m.id_musica, a.id_artista
FROM musica_random m, artistas_random a
ON CONFLICT DO NOTHING;

SELECT a1.nome_artista AS artista_1, a2.nome_artista AS artista_2, COUNT(*) AS colabs
FROM artista_musica p1
JOIN artista_musica p2 ON p1.id_musica = p2.id_musica AND p1.id_artista < p2.id_artista
JOIN artista a1 ON p1.id_artista = a1.id_artista
JOIN artista a2 ON p2.id_artista = a2.id_artista
GROUP BY a1.nome_artista, a2.nome_artista
ORDER BY colabs DESC
LIMIT 10;


/*
----------------------------------------------------------------------------------------
                                    Query 17
----------------------------------------------------------------------------------------
Objetivo: Artistas mais ecléticos
Formato da tabela: música + artista + nº de likes

Esta query mostra os artistas que produzem músicas em mais géneros musicais diferentes — ou seja, os mais versáteis.
A partir de artist faz JOIN das tabelas artista_musica, musica e musica_genero para ver quais os artistas que têm mais gêneros musicais.
Agrupa pelo nome do artista e ordena o total de géneros por ordem decrescente.
...
*/
SELECT a.nome_artista AS artista, COUNT(DISTINCT mg.id_genero) AS total_generos
FROM artista a
JOIN artista_musica am ON a.id_artista = am.id_artista
JOIN musica m ON am.id_musica = m.id_musica
JOIN musica_genero mg ON m.id_musica = mg.id_musica
GROUP BY a.nome_artista
ORDER BY total_generos DESC;

/*
----------------------------------------------------------------------------------------
                                    Query 18
----------------------------------------------------------------------------------------
Objetivo: Estatísticas de álbuns
Formato da tabela: nome do albúm + nome do artista + total de músicas no albúm + total de reproduções do albúm

Esta query gera um ranking de álbuns com base no número total de reproduções.  
Ela junta as tabelas album, musica, artista_musica, artista e reproducao para relacionar cada álbum com as suas músicas, os artistas que as artista_musicairam e as respetivas reproduções.  
Para cada álbum e artista, conta-se o número de músicas distintas (COUNT DISTINCT m.id_musica) e o número total de reproduções (COUNT r.id_reproducao).  
O LEFT JOIN com reproducao garante que músicas sem reproduções ainda sejam incluídas no resultado.  
O GROUP BY agrupa os dados por álbum e artista, e o ORDER BY organiza a lista em ordem decrescente de reproduções, mostrando primeiro os álbuns mais ouvidos.
*/
SELECT al.nome_album, a.nome_artista, COUNT(DISTINCT m.id_musica) AS total_musicas, COUNT(r.id_reproducao) AS total_reproducoes
FROM album al
JOIN musica_album ma ON al.id_album = ma.id_album
JOIN musica m ON ma.id_musica = m.id_musica
JOIN artista_musica am ON m.id_musica = am.id_musica
JOIN artista a ON am.id_artista = a.id_artista
LEFT JOIN reproducao r ON m.id_musica = r.id_musica
GROUP BY al.nome_album, a.nome_artista
ORDER BY total_reproducoes DESC;


/*
----------------------------------------------------------------------------------------
                                    Query 19
----------------------------------------------------------------------------------------
Objetivo: Ranking de utilizadores mais ativos
Formato da tabela: nome do utilizador + total de reproduções do utilizador + músicas diferentes ouvidas pelo utilizador

Esta query gera um ranking dos 10 utilizadores mais ativos em termos de reproduções.  
Ela junta as tabelas utilizador e reproducao para relacionar cada utilizador com as suas execuções de músicas.  
Para cada utilizador, conta o número total de reproduções (COUNT r.id_reproducao) e também o número de músicas distintas ouvidas (COUNT DISTINCT r.id_musica).  
O GROUP BY agrupa os resultados por utilizador, o ORDER BY organiza em ordem decrescente de total de reproduções, e o LIMIT 10 garante que apenas os 10 utilizadores mais ativos sejam devolvidos.
*/
SELECT u.nome_utilizador, COUNT(r.id_reproducao) AS total_reproducoes, COUNT(DISTINCT r.id_musica) AS musicas_diferentes
FROM utilizador u
JOIN reproducao r ON u.id_utilizador = r.id_utilizador
GROUP BY u.nome_utilizador
ORDER BY total_reproducoes DESC
LIMIT 10;


/*
----------------------------------------------------------------------------------------
                                    Query 20
----------------------------------------------------------------------------------------
Objetivo: Estatísticas gerais da plataforma
Formato da tabela: total de utilizadores + total de músicas + total de artistas + total de albuns + total de reproduções

Esta query devolve estatísticas gerais da base de dados, apresentando contagens agregadas de várias entidades principais.
Para isso, utiliza subqueries independentes (SELECT COUNT(*)) que contam o número total de registos em cada tabela: 
- utilizador (total de utilizadores registados), 
- musica (total de músicas), 
- artista (total de artistas), 
- album (total de álbuns), 
- reproducao (total de reproduções efetuadas).  
O resultado final é uma única linha com estas cinco métricas, funcionando como um resumo global da dimensão da base de dados.
*/
SELECT (SELECT COUNT(*) FROM utilizador) AS total_utilizadores,
       (SELECT COUNT(*) FROM musica) AS total_musicas,
       (SELECT COUNT(*) FROM artista) AS total_artistas,
       (SELECT COUNT(*) FROM album) AS total_albuns,
       (SELECT COUNT(*) FROM reproducao) AS total_reproducoes;