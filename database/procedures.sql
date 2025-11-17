/* Grupo 14 - TP 13; Carolina Guedelha, nº 64126; Maria Gonçalves, nº 64159; Viviana Lourenço, nº 64165 */

SET search_path TO bd014_schema, public;
/*
----------------------------------------------------------------------------------------
                                Função 1:
        Objetivo: Músicas em comum (Top 100 global vs Top 10 utilizador)
        Formato da tabela: nome da música + nome do artista
----------------------------------------------------------------------------------------
Esta função retorna as músicas em comum entre o Top 100 mais reproduzido no geral e o Top 10 mais reproduzido por um utilizador específico (passado como parâmetro). 
Primeiro, a subquery t100 seleciona as 100 músicas mais tocadas no sistema, agrupando por id_musica e ordenando pela contagem de reproduções. 
Depois, a subquery t10 seleciona as 10 músicas mais tocadas pelo utilizador indicado, também agrupando por id_musica e ordenando pela contagem de reproduções. 
A junção (JOIN) entre t100 e t10 garante que apenas as músicas que aparecem em ambos os rankings sejam retornadas. 
Por fim, a query principal junta novamente com musica e artista para trazer o nome da música e do artista, usando DISTINCT para evitar duplicações no caso de músicas com múltiplos artistas.
*/
CREATE OR REPLACE FUNCTION musicas_em_comum(nome_utilizador VARCHAR(50))
RETURNS TABLE (
    nome_musica VARCHAR(100),
    nome_artista VARCHAR(100)
)
AS $$
    SELECT DISTINCT m.nome_musica, a.nome_artista
    FROM (
        SELECT m.id_musica
        FROM musica m
        JOIN reproducao r ON m.id_musica = r.id_musica
        GROUP BY m.id_musica
        ORDER BY COUNT(r.id_reproducao) DESC
        LIMIT 100
    ) t100
    JOIN (
        SELECT m.id_musica
        FROM musica m
        JOIN reproducao r ON m.id_musica = r.id_musica
        JOIN utilizador u ON r.id_utilizador = u.id_utilizador
        WHERE u.nome_utilizador = nome_utilizador
        GROUP BY m.id_musica
        ORDER BY COUNT(r.id_reproducao) DESC
        LIMIT 10
    ) t10 ON t100.id_musica = t10.id_musica
    JOIN musica m ON m.id_musica = t100.id_musica
    JOIN artista_musica p ON m.id_musica = p.id_musica
    JOIN artista a ON p.id_artista = a.id_artista;
$$ LANGUAGE sql;


/* 
----------------------------------------------------------------------------------------
                                Função 2:
        Objetivo: Pesquisa por termo (música, álbum ou artista)
        Formato da tabela: nome da música + nome do álbum + nome do artista
------------------------------------------------------------------------------------
Esta função implementa uma pesquisa textual que retorna músicas, álbuns (quando existirem) e artistas cujos nomes correspondam (parcial ou totalmente) ao termo de busca fornecido (termo).
Ela junta as tabelas musica, album (via musica_album) e artista (via artista_musica) para relacionar cada música com o respetivo álbum e artista.
O filtro WHERE utiliza ILIKE entre %(símbolo da percentagem) para permitir busca insensível a maiúsculas/minúsculas em três campos: nome da música, nome do álbum e nome do artista.
O LEFT JOIN em album garante que músicas sem álbum também sejam retornadas, enquanto o JOIN em artista exige que a música tenha pelo menos um artista associado.
Por fim, os resultados são ordenados alfabeticamente pelo nome da música.
*/
CREATE OR REPLACE FUNCTION pesquisa_por_termo(termo VARCHAR(100))
RETURNS TABLE (
    musica VARCHAR(100),
    album VARCHAR(100),
    artista VARCHAR(100)
)
AS $$
    SELECT m.nome_musica AS musica, al.nome_album AS album, a.nome_artista AS artista
    FROM musica m
    LEFT JOIN musica_album ma ON m.id_musica = ma.id_musica
    LEFT JOIN album al ON ma.id_album = al.id_album
    JOIN artista_musica am ON m.id_musica = am.id_musica
    JOIN artista a ON am.id_artista = a.id_artista
    WHERE m.nome_musica ILIKE '%' || termo || '%'
       OR al.nome_album ILIKE '%' || termo || '%'
       OR a.nome_artista ILIKE '%' || termo || '%'
    ORDER BY m.nome_musica;
$$ LANGUAGE sql;


/*
----------------------------------------------------------------------------------------
                                Função 3:
        Objetivo: Momentos em que o utilizador mais ouve música
        Formato da tabela: dia da semana + hora + nº de reproduções
-------------------------------------------------------------------------------------
Esta função gera uma análise do padrão de escuta de um utilizador específico (identificado por id_utilizador).
Ela transforma a coluna data_hora em duas dimensões: 
- o dia da semana (TO_CHAR com formato 'Day', que devolve o nome do dia), 
- e a hora do dia (EXTRACT(HOUR)).
Em seguida, conta quantas reproduções ocorreram em cada combinação de dia da semana e hora.
O GROUP BY agrupa os resultados por estas duas dimensões.
O ORDER BY organiza a saída primeiro pelo nome do dia (em ordem alfabética) e depois pela hora.
O resultado final mostra, para cada dia e hora, o número total de músicas reproduzidas pelo utilizador.
*/
CREATE OR REPLACE FUNCTION momentos_utilizador_mais_ouve_musica(id_utilizador INT)
RETURNS TABLE (
    dia_semana VARCHAR(15),
    hora INT,
    total_reproducoes INT
)
AS $$
    SELECT TO_CHAR(r.data_hora, 'Day') AS dia_semana, EXTRACT(HOUR FROM r.data_hora)::INT AS hora, COUNT(*) AS total_reproducoes
    FROM reproducao r
    WHERE r.id_utilizador = id_utilizador
    GROUP BY dia_semana, hora
    ORDER BY dia_semana, hora;
$$ LANGUAGE sql;


/*
----------------------------------------------------------------------------------------
                                Função 4:
        Objetivo: Lista de músicas com like por utilizador
        Formato da tabela: utilizador + lista de músicas + contagem
------------------------------------------------------------------------------------
Esta função retorna, para um utilizador específico (identificado por p_id_utilizador), um resumo das músicas às quais ele deu "like". 
Seleciona o nome do utilizador, uma lista agregada (STRING_AGG) com os títulos das músicas "avaliadas"s (ordenados alfabeticamente dentro da lista) e a quantidade total de músicas distintas com "like". 
Para isso, junta a tabela likes com utilizador e musica, garantindo a relação entre quem gostou e quais músicas foram "avaliadas"s.
O GROUP BY agrupa os resultados por utilizador.
Não há ORDER BY na query principal, apenas dentro do STRING_AGG, que organiza os títulos das músicas em ordem alfabética dentro da lista.
*/
CREATE OR REPLACE FUNCTION likes_utilizador(p_id_utilizador INT)
RETURNS TABLE (
    nome_utilizador VARCHAR(100),
    lista_musicas_com_like TEXT,
    quantidade_musicas_com_like INT
)
AS $$
    SELECT u.nome_utilizador, STRING_AGG(DISTINCT m.nome_musica, ', ' ORDER BY m.nome_musica) AS lista_musicas_com_like, COUNT(DISTINCT m.id_musica) AS quantidade_musicas_com_like
    FROM likes ls
    JOIN utilizador u ON u.id_utilizador = ls.id_utilizador
    JOIN musica m ON m.id_musica = ls.id_musica
    WHERE u.id_utilizador = p_id_utilizador
    GROUP BY u.nome_utilizador;
$$ LANGUAGE sql;


/*
----------------------------------------------------------------------------------------
                                Função 5:
        Objetivo: Playlists mais ouvidas por utilizador
        Formato da tabela: id da playlist + nome da playlist + total de reproduções
----------------------------------------------------------------------------------------
Esta função apresenta as playlists mais ouvidas por um utilizador específico (identificado por p_id_utilizador).
O objetivo é mostrar, para esse utilizador, todas as playlists às quais ele está associado (via utilizador_playlist) e que têm músicas reproduzidas, juntamente com o total de reproduções.
Primeiro, faz-se um JOIN entre utilizador e playlist através da tabela utilizador_playlist, para identificar as playlists ligadas ao utilizador.
De seguida, relaciona-se a playlist com playlist_musica e musica, e junta-se a tabela reproducao para contabilizar quantas vezes as músicas dessas playlists foram ouvidas.
Por fim, utiliza-se GROUP BY para agrupar os resultados por playlist, e HAVING COUNT(r.id_reproducao) > 0 para garantir que apenas aparecem playlists com pelo menos uma reprodução.
A saída é ordenada por total de reproduções em ordem decrescente, mostrando primeiro as playlists mais ouvidas.
*/
CREATE OR REPLACE FUNCTION top_playlists_utilizador(p_id_utilizador INT)
RETURNS TABLE (
    id_playlist INT,
    nome_playlist VARCHAR(100),
    total_reproducoes INT
)
AS $$
    SELECT 
        p.id_playlist, 
        p.nome_playlist,
        COUNT(r.id_reproducao) AS total_reproducoes
    FROM utilizador u
    JOIN utilizador_playlist up ON u.id_utilizador = up.id_utilizador
    JOIN playlist p ON up.id_playlist = p.id_playlist
    JOIN playlist_musica pm ON p.id_playlist = pm.id_playlist
    JOIN musica m ON m.id_musica = pm.id_musica
    JOIN reproducao r ON m.id_musica = r.id_musica
    WHERE u.id_utilizador = p_id_utilizador
    GROUP BY p.id_playlist, p.nome_playlist
    HAVING COUNT(r.id_reproducao) > 0
    ORDER BY total_reproducoes DESC;
$$ LANGUAGE sql;


/*__________________________________Triggers__________________________________________*/

/*
----------------------------------------------------------------------------------------
                                    Trigger 1
----------------------------------------------------------------------------------------
Objetivo: Não ter músicas nos favoritos, se lhe der um dislike

Este trigger funciona para garantir que músicas não fiquem guardadas como favoritas, se o 
utilizador já não gosta delas, mesmo que as tabelas dos likes e dos favoritos sejam diferentes.
Se uma música receber dislike de um utlizador, esta deixa de estar disponível nos favoritos,
funciona quando depois de inserts ou updates na tabela likes e faz delete na tabela favoritos.
*/

CREATE OR REPLACE FUNCTION dislike_remove_favorito()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.tipo_reacao = 'dislike' THEN
        DELETE FROM favoritos
        WHERE id_musica = NEW.id_musica AND id_utilizador = NEW.id_utilizador;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_dislike_remove_favorito
AFTER INSERT OR UPDATE ON likes
FOR EACH ROW
EXECUTE FUNCTION dislike_remove_favorito();


/*
----------------------------------------------------------------------------------------
                                    Trigger 2
----------------------------------------------------------------------------------------
Objetivo: Limitar numero de playlists que utilizadores grátis podem criar

Este trigger funciona para limitar o número de playlist que utilizadores com o tipo de conta
grátis podem criar. Funciona antes de um insert na tabela utilizador_playlist e faz COUNT(*)
do número de playlists atuais de um utilizador grátis para que não crie mais que 5 playlists.
*/

CREATE OR REPLACE FUNCTION limitar_playlists_gratis()
RETURNS TRIGGER AS $$
BEGIN
    IF (SELECT tipo_conta FROM utilizador WHERE id_utilizador = NEW.id_utilizador) = 'gratis'
       AND (SELECT COUNT(*) FROM utilizador_playlist WHERE id_utilizador = NEW.id_utilizador) >= 5 THEN
        RAISE EXCEPTION 'Utilizadores grátis só podem criar até 5 playlists.';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_limitar_playlists_gratis
BEFORE INSERT ON utilizador_playlist
FOR EACH ROW
EXECUTE FUNCTION limitar_playlists_gratis();


/*
----------------------------------------------------------------------------------------
                                    Trigger 3
----------------------------------------------------------------------------------------
Objetivo: Meter conta para gratis se a subscrição tiver expirado

Este trigger funciona depois de um update ou insert na tabela subscricao, se o final da 
subscricao for antes da data atual faz update da tabela utilizador e faz set do tipo de 
conta como grátis. Deste modo, o tipo de conta é atualizado quando a subscrição termina.
*/

CREATE OR REPLACE FUNCTION expira_subscricao()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.final_subscricao < CURRENT_DATE THEN
        UPDATE utilizador
        SET tipo_conta = 'gratis'
        WHERE id_utilizador IN ( SELECT id_utilizador FROM utilizador_subscricao WHERE id_subscricao = NEW.id_subscricao);
        INSERT INTO utilizador_subscricao (id_utilizador, id_subscricao)
        SELECT u.id_utilizador, NEW.id_subscricao
        FROM utilizador u
        WHERE u.id_utilizador NOT IN (SELECT id_utilizador FROM utilizador_subscricao) AND u.tipo_conta = 'gratis';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_expira_subscricao
AFTER UPDATE OR INSERT ON subscricao
FOR EACH ROW
EXECUTE FUNCTION expira_subscricao();


/*
----------------------------------------------------------------------------------------
                                    Trigger 4
----------------------------------------------------------------------------------------
Objetivo: Passar conta para premium quando há pagamento

Este trigger funciona depois de um insert na tabela pagamento, se houver insert na tabela
pagamento significa que o utilizador pagou e como tal tem premium, o que faz com que o
tipo_conta na tabela utilizador passe a ser alterado para premium. Quando isso acontece
é eliminada a relação utilizador_subscriçao que é a grátis e fica só na tabela de pagamento.
De forma a não haver duplicações de utilizadores em dois tipos de subscrição diferentes.
*/

CREATE OR REPLACE FUNCTION pagamento_premium()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE utilizador
    SET tipo_conta = 'premium'
    WHERE id_utilizador = NEW.id_utilizador;
    DELETE FROM utilizador_subscricao
    WHERE id_utilizador = NEW.id_utilizador;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_pagamento_premium
AFTER INSERT ON pagamento
FOR EACH ROW
EXECUTE FUNCTION pagamento_premium();