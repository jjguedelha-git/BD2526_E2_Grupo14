/*Grupo 14 - TP 13; Carolina Guedelha, nº 64126; Maria Gonçalves, nº 64159; Viviana Lourenço, nº 64165*/

SET search_path TO bd014_schema, public;

/*
----------------------------------------------------------------------------------------
                                CASOS LIMITE VÁLIDOS
----------------------------------------------------------------------------------------
A partir deste ponto, vamos testar os limites das nossas inserções de dados pricipalmente
as restrições de integridade de domínio, todos os seguintes exemplos serão executáveis
porque apesar de estarem no limite são aceitáveis à luz das regras de integridade establecidas
no schema. Não testamos todas as regras mas os exemplos seguintes provam as inserções continuam
a ser executadas mesmo em casos limite.
*/

/* ---------- Tabela de utilizadores ---------- */
/* Nome com exatamente 5 caracteres, email mínimo válido com 8 caracteres (inclui '@' e '.')*/
INSERT INTO utilizador (nome_utilizador, email) VALUES ('Maria', 'a@b.com.');

/* ---------- Tabela de artista ---------- */
/* Nome com exatamente 3 caracteres */
INSERT INTO artista (nome_artista, pais) VALUES ('ABC', 'Portugal');

/* ---------- Tabela da playlist ---------- */
/* Nome com exatamente 80 caracteres */
INSERT INTO playlist (nome_playlist, descricao_playlist, data_criacao, visibilidade) VALUES (repeat('N', 80), 'Playlist no limite de nome', CURRENT_DATE, 'publica');
/* Descrição com exatamente 300 caracteres */
INSERT INTO playlist (nome_playlist, descricao_playlist, data_criacao, visibilidade) VALUES ('My Mix', repeat('D', 300), CURRENT_DATE, 'privada');

/* ---------- Tabela de genero ---------- */
/* Nome de género com exatamente 50 caracteres */
INSERT INTO genero (genero_musical) VALUES (repeat('G', 50));

/* ---------- Tabela de musica ---------- */
/* Duração mínima válida (10 segundos) */
INSERT INTO musica (nome_musica, faixa, duracao, ano_lancamento, direitos_autor) VALUES ('Curta', 'faixa010', '00:00:10', 2020, 'Autor X');
/* Duração máxima válida (15 minutos) */
INSERT INTO musica (nome_musica, faixa, duracao, ano_lancamento, direitos_autor) VALUES ('Longa', 'faixa015', '00:15:00', 2021, 'Autor Y');
/* Ano mínimo permitido (1850) */
INSERT INTO musica (nome_musica, faixa, duracao, ano_lancamento, direitos_autor) VALUES ('Antiga', 'faixa1850', '00:03:00', 1850, 'Autor Z');
/* Ano máximo permitido (ano atual) */
INSERT INTO musica (nome_musica, faixa, duracao, ano_lancamento, direitos_autor) VALUES ('Recente', 'faixa2025', '00:03:30', EXTRACT(YEAR FROM CURRENT_DATE), 'Autor W');

/* ---------- Tabela do album ---------- */
/* Ano mínimo permitido (1850) */
INSERT INTO album (nome_album, ano_lancamento) VALUES ('Clássica', 1850);
/* Ano máximo permitido (ano atual) */
INSERT INTO album (nome_album, ano_lancamento) VALUES ('Atual', EXTRACT(YEAR FROM CURRENT_DATE));
/* Nome com exatamente 80 caracteres */
INSERT INTO album (nome_album, ano_lancamento) VALUES (repeat('A', 80), 2024);

/* ---------- Tabela da subscricao ---------- */
/* Datas iguais (permitido, já que final >= início) */
INSERT INTO subscricao (inicio_subscricao, final_subscricao, preco) VALUES ('2025-11-09', '2025-11-09', 10.00);

/* ---------- Tabela de reproducao ---------- */
/* Dispositivo com exatamente 50 caracteres */
INSERT INTO reproducao (dispositivo, localizacao) VALUES (repeat('D', 50), 'Lisboa');
/* Localização com exatamente 100 caracteres */
INSERT INTO reproducao (dispositivo, localizacao) VALUES ('PC', repeat('L', 100));
/*

----------------------------------------------------------------------------------------
                                CASOS LIMITE INVÁLIDOS
----------------------------------------------------------------------------------------
A partir deste ponto, vão começar a surgir erros, visto que os casos limite estão a ir 
contra os nossos checks, definições e regras de integridade. Todos os erros seguintes são
propositados para garantir que não ocorrem inserções que não respeitam as restrições que
establecemos no schema.
*/

/* ---------- Tabela de utilizadores ---------- */

-- Nome com menos de 5 caracteres
INSERT INTO utilizador (nome_utilizador, email) VALUES ('Ana', 'ana@email.com');
-- Email sem '@' ou domínio
INSERT INTO utilizador (nome_utilizador, email) VALUES ('Joana Silva', 'joanaemail.com');
-- Email com menos de 8 caracteres
INSERT INTO utilizador (nome_utilizador, email) VALUES ('Carlos Lima', 'a@b.c');
-- Nome com mais de 100 caracteres
INSERT INTO utilizador (nome_utilizador, email) VALUES (repeat('X', 101), 'longname@example.com');


/* ---------- Tabela de artista ---------- */

-- Nome com menos de 3 caracteres
INSERT INTO artista (nome_artista, pais) VALUES ('AB', 'Portugal');
-- Nome com mais de 30 caracteres
INSERT INTO artista (nome_artista, pais) VALUES (repeat('Z', 31), 'Brasil');


/* ---------- Tabela da playlist ---------- */

-- Nome da playlist com mais de 80 caracteres
INSERT INTO playlist (nome_playlist, descricao_playlist, data_criacao, visibilidade) VALUES (repeat('P', 81), 'Playlist com nome no limite', '2025-11-08', 'publica');
-- Descrição com mais de 300 caracteres
INSERT INTO playlist (nome_playlist, descricao_playlist, data_criacao, visibilidade) VALUES ('Relax', repeat('D', 301), '2025-11-08', 'privada');
-- Visibilidade inválida
INSERT INTO playlist (nome_playlist, descricao_playlist, data_criacao, visibilidade) VALUES ('Erro', 'Teste de visibilidade inválida', '2025-11-08', 'oculta'); -- erro esperado


/* ---------- Tabela de genero ---------- */

-- Inserção com nome de género musical extremamente longo
INSERT INTO genero (genero_musical) VALUES (repeat('X', 51));
-- Inserção com nome duplicado
INSERT INTO genero (genero_musical) VALUES ('Pop');
INSERT INTO genero (genero_musical) VALUES ('Pop'); -- erro esperado


/* ---------- Tabela de musica ---------- */

-- Duração abaixo do mínimo
INSERT INTO musica (nome_musica, faixa, duracao, ano_lancamento, direitos_autor) VALUES ('Curta', 'faixa001', TIME '00:00:05', 2020, 'Autor X');
-- Duração acima do máximo
INSERT INTO musica (nome_musica, faixa, duracao, ano_lancamento, direitos_autor) VALUES ('Longa', 'faixa002', TIME '00:20:00', 2020, 'Autor Y');
-- Ano anterior a 1850
INSERT INTO musica (nome_musica, faixa, duracao, ano_lancamento, direitos_autor) VALUES ('Antiga', 'faixa003', TIME '00:03:00', 1800, 'Autor Z');
-- Faixa duplicada
INSERT INTO musica (nome_musica, faixa, duracao, ano_lancamento, direitos_autor) VALUES ('Repetida', 'faixa001', TIME '00:03:00', 2021, 'Autor W');


/* ---------- Tabela do album ---------- */

-- Ano anterior a 1850
INSERT INTO album (nome_album, ano_lancamento) VALUES ('Vintage', 1700);
-- Nome com mais de80 caracteres
INSERT INTO album (nome_album, ano_lancamento) VALUES (repeat('A', 81), 2022);


/* ---------- Tabela de recomendacoes ---------- */

-- Inserção com data futura
INSERT INTO recomendacoes (data_seguido) VALUES ('2100-01-01');


/* ---------- Tabela de pagamento ---------- */

-- Referência a subscrição inexistente
INSERT INTO pagamento (id_subscricao, id_meio_pagamento, id_utilizador) VALUES (999, 1, 1);
-- Referência a utilizador inexistente
INSERT INTO pagamento (id_subscricao, id_meio_pagamento, id_utilizador) VALUES (1, 1, 999);


/* ---------- Tabela do meio_pagamento ---------- */

-- Tipo de pagamento duplicado
INSERT INTO meio_pagamento (tipo_pagamento) VALUES ('Cartão');
INSERT INTO meio_pagamento (tipo_pagamento) VALUES ('Cartão'); -- erro esperado


/* ---------- Tabela da subscricao ---------- */

-- Data final anterior à inicial
INSERT INTO subscricao (inicio_subscricao, final_subscricao, preco) VALUES ('2025-12-01', '2025-11-01', 10.00);


/* ---------- Tabela de reproducao ---------- */

-- Dispositivo com mais de 50 caracteres
INSERT INTO reproducao (dispositivo, localizacao, id_utilizador, id_musica) VALUES (repeat('D', 51), 'Lisboa', 1, 1);
-- Localização com mais de 100 caracteres
INSERT INTO reproducao (dispositivo, localizacao, id_utilizador, id_musica) VALUES ('PC', repeat('L', 101), 1, 1);


BEGIN;


/*
----------------------------------------------------------------------------------------
                                Testes aos TRIGGERS
----------------------------------------------------------------------------------------
Para verificar o seu bom funcionamento.
*/

/* ---------- TRIGGER 1 - trigger_dislike_remove_favorito ---------- */
/*Cria um utilizador e uma música*/
INSERT INTO utilizador (nome_utilizador, email) VALUES ('Carlos Marco', 'carlos@examplo.com');
INSERT INTO musica (nome_musica, faixa, duracao, ano_lancamento, direitos_autor) VALUES ('Canção de Outono', 'faixa100', TIME '00:03:00', 2020, 'Autor Feliz');
/*Adiciona a música aos favoritos*/
INSERT INTO favoritos (id_musica, id_utilizador) VALUES (1, 1);
/*podemos confirmar que a música está mesmo nos favoritos*/
SELECT * FROM favoritos;
/*dar um LIKE (não remove favorito)*/
INSERT INTO likes (id_musica, id_utilizador, tipo_reacao) VALUES (1, 1, 'like');
/*dar um DISLIKE (deve ativar o trigger e remover dos favoritos)*/
UPDATE likes SET tipo_reacao = 'dislike' WHERE id_musica = 1 AND id_utilizador = 1;
/*Podemos verificar se foi removido dos favoritos(não deve lá estar)*/
SELECT * FROM favoritos;


/* ---------- TRIGGER 2 - trigger_limitar_playlists_gratis ---------- */
/*Cria um utilizador grátis*/
INSERT INTO utilizador (nome_utilizador, email, tipo_conta) VALUES ('Maria Gratis', 'maria.gratis@examplo.com', 'gratis');
/*Cria 6 playlists*/
DO $$
BEGIN
    FOR i IN 1..6 LOOP
        INSERT INTO playlist (nome_playlist, visibilidade)
        VALUES (concat('Playlist_', i), 'publica');
    END LOOP;
END $$;
/*Associa as 5 primeiras playlists ao utilizador (deve funcionar)*/
INSERT INTO utilizador_playlist (id_utilizador, id_playlist) VALUES (2, 1);
INSERT INTO utilizador_playlist (id_utilizador, id_playlist) VALUES (2, 2);
INSERT INTO utilizador_playlist (id_utilizador, id_playlist) VALUES (2, 3);
INSERT INTO utilizador_playlist (id_utilizador, id_playlist) VALUES (2, 4);
INSERT INTO utilizador_playlist (id_utilizador, id_playlist) VALUES (2, 5);
/*Tenta associar a 6 (deve falhar por lançar o erro do trigger que dá o aviso e impede a criação)*/
INSERT INTO utilizador_playlist (id_utilizador, id_playlist) VALUES (2, 6);

/* ---------- TRIGGER 3 - trigger_expira_subscricao ---------- */
/*Cria um utilizador com uma conta premium*/
INSERT INTO utilizador (nome_utilizador, email, tipo_conta) VALUES ('Vitor Premium', 'vitor@premium.com', 'premium');
/*Cria uma subscrição que expirou no dia antes da inserção*/
INSERT INTO subscricao (inicio_subscricao, final_subscricao, preco) VALUES ('2025-10-01', '2025-11-08', 9.99);
/*metemos os valores para relacionar o utilizador com a subscrição*/
INSERT INTO utilizador_subscricao (id_utilizador, id_subscricao) VALUES (3, 1);
/*atualizar a subscrição (o trigger é AFTER UPDATE/INSERT aqui testamos o update)*/
UPDATE subscricao SET final_subscricao = final_subscricao WHERE id_subscricao = 1;
/*podemos verificar se a conta do utilizador mudou para gratis*/
SELECT nome_utilizador, tipo_conta FROM utilizador WHERE id_utilizador = 3;


/* ---------- TRIGGER 4 - trigger_pagamento_premium ---------- */
/*Cria meio de pagamento*/
INSERT INTO meio_pagamento (tipo_pagamento) VALUES ('Cartão de Crédito');
/*Criauma uma subscrição atual ativa*/
INSERT INTO subscricao (inicio_subscricao, final_subscricao, preco) VALUES ('2025-11-01', '2025-12-01', 9.99);
/*Cria um utilizador grátis*/
INSERT INTO utilizador (nome_utilizador, email, tipo_conta) VALUES ('Marta Teste', 'marta@example.com', 'gratis');
/*Associamos o utilizador à subscrição (grátis)*/
INSERT INTO utilizador_subscricao (id_utilizador, id_subscricao) VALUES (4, 2);
/*Fazemos o pagamento, o que aciona o trigger e muda a conta para premium)*/
INSERT INTO pagamento (id_subscricao, id_meio_pagamento, id_utilizador) VALUES (2, 1, 4);
/*Verifica se tipo_conta passou a premium*/
SELECT nome_utilizador, tipo_conta FROM utilizador WHERE id_utilizador = 4;
/*Verifica se relação gratuita foi removida*/
SELECT * FROM utilizador_subscricao WHERE id_utilizador = 4;
ROLLBACK;