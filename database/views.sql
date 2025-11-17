/* Grupo 14 - TP 13; Carolina Guedelha, nº 64126; Maria Gonçalves, nº 64159; Viviana Lourenço, nº 64165 */

SET search_path TO bd014_schema, public;

/*
----------------------------------------------------------------------------------------
                                View 1:
        Objetivo: Estatísticas das músicas (com duração média de reproduções real)
        Formato da tabela: id da música + nome da música + nome do artista 
                           + total de reproduções + total de likes + duração média de reproduções
----------------------------------------------------------------------------------------
Esta view apresenta, para cada música, o total de reproduções, total de likes e a duração média das reproduções.
A duração média é calculada sobre a coluna de duração da tabela reproducao (m.duracao).
Usa-se COALESCE para não rebentar quando não há reproduções (retorna 0.00).
*/
CREATE OR REPLACE VIEW view_estatisticas_musicas AS
SELECT m.id_musica, m.nome_musica, a.nome_artista,
    COUNT(DISTINCT r.id_reproducao) AS total_reproducoes,
    COUNT(DISTINCT l.id_like) AS total_likes,
    COALESCE(AVG(m.duracao), INTERVAL '0 seconds') AS duracao_media
FROM musica m
JOIN artista_musica am ON m.id_musica = am.id_musica
JOIN artista a ON am.id_artista = a.id_artista
LEFT JOIN reproducao r ON m.id_musica = r.id_musica
LEFT JOIN likes l ON m.id_musica = l.id_musica
GROUP BY m.id_musica, m.nome_musica, a.nome_artista;


/*
----------------------------------------------------------------------------------------
                                View 2:
        Objetivo: Resumo da atividade dos utilizadores
        Formato da tabela: id do utilizador + nome do utilizador 
                           + total de reproduções + total de playlists + total de likes
----------------------------------------------------------------------------------------
Esta view apresenta um resumo da atividade de cada utilizador na plataforma.
Mostra, para cada utilizador, o número total de músicas reproduzidas, o número de playlists criadas
e o total de likes dados.
Foram utilizados LEFT JOINs para incluir também utilizadores que ainda não realizaram nenhuma destas ações.
O GROUP BY agrupa os resultados por utilizador.
*/
CREATE OR REPLACE VIEW view_atividade_utilizadores AS
SELECT u.id_utilizador, u.nome_utilizador,
    COUNT(DISTINCT r.id_reproducao) AS total_reproducoes,
    COUNT(DISTINCT p.id_playlist)   AS total_playlists,
    COUNT(DISTINCT l.id_like)       AS total_likes
FROM utilizador u
LEFT JOIN reproducao r        ON u.id_utilizador = r.id_utilizador
LEFT JOIN utilizador_playlist up ON u.id_utilizador = up.id_utilizador
LEFT JOIN playlist p          ON up.id_playlist = p.id_playlist
LEFT JOIN likes l             ON u.id_utilizador = l.id_utilizador
GROUP BY u.id_utilizador, u.nome_utilizador;


/*
----------------------------------------------------------------------------------------
                                View 3:
        Objetivo: Playlists mais populares
        Formato da tabela: id da playlist + nome da playlist 
                           + total de músicas + total de reproduções
----------------------------------------------------------------------------------------
Esta view apresenta as playlists mais populares com base nas reproduções das músicas que fazem parte delas.
Mostra, para cada playlist, o número total de músicas e o total de reproduções associadas às suas músicas.
Utiliza-se JOIN entre playlist e playlist_musica para obter as músicas de cada playlist,
e LEFT JOIN com reproducao para contabilizar as reproduções dessas músicas.
O GROUP BY agrupa os resultados por playlist.
*/
CREATE OR REPLACE VIEW view_playlists_populares AS
SELECT p.id_playlist,p.nome_playlist,
    COUNT(DISTINCT pm.id_musica) AS total_musicas,
    COUNT(DISTINCT r.id_reproducao) AS total_reproducoes
FROM playlist p
JOIN playlist_musica pm ON p.id_playlist = pm.id_playlist
LEFT JOIN reproducao r ON pm.id_musica = r.id_musica
GROUP BY p.id_playlist, p.nome_playlist;