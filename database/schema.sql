/*Grupo 14 - TP 13; Carolina Guedelha, nº 64126; Maria Gonçalves, nº 64159; Viviana Lourenço, nº 64165*/
--DROP SCHEMA bd014_schema CASCADE;
--CREATE SCHEMA bd014_schema;


SET search_path TO bd014_schema, public;
/*nota: nas chaves primárias o NOT NULL está implicito não é preciso por*/

/*nota2: nas chaves estrangeiras o NOT NULL é necessário se quisermos que todos sejam diferente de NULL*/
CREATE TYPE tipo_conta_enum AS ENUM ('gratis', 'premium');

CREATE TABLE utilizador (
    id_utilizador SERIAL,
    nome_utilizador VARCHAR(100) NOT NULL,
    email VARCHAR(50) UNIQUE NOT NULL,
    tipo_conta tipo_conta_enum NOT NULL DEFAULT 'gratis',
    PRIMARY KEY (id_utilizador),
    CHECK (email LIKE '%@%.%' AND char_length(email) >= 8),
    CHECK (char_length(nome_utilizador) >= 5)
);


SELECT * FROM utilizador;


CREATE TABLE artista (
    id_artista SERIAL,
    nome_artista VARCHAR(30) NOT NULL,
    pais VARCHAR(60),
    PRIMARY KEY (id_artista),
    CHECK (char_length(nome_artista) >= 3)
);

CREATE TYPE visibilidade_enum AS ENUM ('publica', 'privada');

CREATE TABLE playlist (
    id_playlist SERIAL,
    nome_playlist VARCHAR(80) NOT NULL,
    descricao_playlist VARCHAR(300),
    data_criacao DATE,
    visibilidade visibilidade_enum NOT NULL,
    PRIMARY KEY (id_playlist));

CREATE TABLE genero (
    id_genero SERIAL,
    genero_musical VARCHAR(50) UNIQUE NOT NULL,
    PRIMARY KEY (id_genero));

CREATE TABLE musica (
    id_musica SERIAL,
    nome_musica VARCHAR(50) NOT NULL,
    faixa VARCHAR(500) NOT NULL UNIQUE, /*nao meter blobs com musica para a bd*/
    duracao TIME NOT NULL,
    ano_lancamento INT NOT NULL, /*estava YEAR não compatível com P usar INT*/
    direitos_autor VARCHAR(1000) NOT NULL,
    letra TEXT,
    PRIMARY KEY (id_musica),
    CHECK (duracao >= TIME '00:00:10' AND duracao <= TIME '00:15:00'),
    CHECK (ano_lancamento BETWEEN 1850 AND EXTRACT(YEAR FROM CURRENT_DATE))
);

CREATE TABLE album (
    id_album SERIAL,
    nome_album VARCHAR(80) NOT NULL,
    ano_lancamento INT NOT NULL, /*estava YEAR não compatível com P usar INT*/
    capa_album VARCHAR(500), /*nao meter blobs com imagem para a bd*/
    PRIMARY KEY (id_album),
    CHECK (ano_lancamento BETWEEN 1850 AND EXTRACT(YEAR FROM CURRENT_DATE))    
);

CREATE TABLE recomendacoes (
    id_recomendacao SERIAL,
    data_seguido DATE NOT NULL DEFAULT CURRENT_DATE,
    PRIMARY KEY (id_recomendacao)
);

CREATE TABLE subscricao (
    id_subscricao SERIAL,
    inicio_subscricao DATE NOT NULL,
    final_subscricao DATE NOT NULL,
    preco DECIMAL(10,2) DEFAULT NULL,
    /*ou DEFAULT 0 fazer check que o preco tem de corresponder ao enum*/
    PRIMARY KEY (id_subscricao),
    CHECK  (final_subscricao >= inicio_subscricao)
    /*CHECK ((plano_subscricao = 'gratis' AND preco IS NULL) OR (plano_subscricao = 'premium' AND preco IS NOT NULL))*/ /*já não existe plano_subscricao aqui*/
);

CREATE TABLE meio_pagamento (
    id_meio_pagamento SERIAL,
    tipo_pagamento VARCHAR(80) NOT NULL UNIQUE,
    PRIMARY KEY (id_meio_pagamento)
);

CREATE TABLE pagamento ( /*relações pagamento_premium, meio_pagamento_pagamento,*/ /*sera que é preciso fazer uma conta ativo e nao ativo*/
    id_pagamento SERIAL,
    data_pagamento DATE NOT NULL DEFAULT CURRENT_DATE,
    id_subscricao INT,
    id_meio_pagamento INT,
    id_utilizador INT,
    PRIMARY KEY (id_pagamento),
    FOREIGN KEY (id_subscricao) REFERENCES subscricao(id_subscricao)
    ON DELETE SET NULL
    ON UPDATE CASCADE,
    FOREIGN KEY (id_meio_pagamento) REFERENCES meio_pagamento(id_meio_pagamento)
    ON DELETE SET NULL
    ON UPDATE CASCADE,
    FOREIGN KEY (id_utilizador) REFERENCES utilizador(id_utilizador)
    ON DELETE CASCADE
    ON UPDATE CASCADE
); 

/*________________________________________________________*/
/*Tabela dos tributos da relação reprodução entre as entidades utilizadores e música*/
CREATE TABLE reproducao (
    id_reproducao SERIAL, /*meter SERIAL para todas as reproduçoes terem o seu número e ficarem guardadas mesmo apagando a música ou o utilizador*/    
    data_hora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    dispositivo VARCHAR(50) NOT NULL,
    localizacao VARCHAR(100),
    id_utilizador INT,    
    id_musica INT,
    PRIMARY KEY (id_reproducao),
    FOREIGN KEY (id_utilizador) REFERENCES utilizador(id_utilizador)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    FOREIGN KEY (id_musica) REFERENCES musica(id_musica)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

/*Tabelas criadas pelas relações entre entidades*/
CREATE TABLE artista_genero ( /*representa*/
    id_artista INT,
    id_genero INT,
    PRIMARY KEY (id_artista, id_genero), 
    FOREIGN KEY (id_artista) REFERENCES artista(id_artista)
        ON DELETE CASCADE
        ON UPDATE CASCADE,    
    FOREIGN KEY (id_genero) REFERENCES genero(id_genero)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE musica_genero ( /*tem_preferencia*/
    id_musica INT,
    id_genero INT,
    PRIMARY KEY (id_musica, id_genero), 
    FOREIGN KEY (id_musica) REFERENCES musica(id_musica)
        ON DELETE CASCADE
        ON UPDATE CASCADE,    
    FOREIGN KEY (id_genero) REFERENCES genero(id_genero)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE utilizador_recomendacoes ( /*considera*/
    id_utilizador_recomendacoes SERIAL,
    id_utilizador INT,
    id_recomendacao INT,
    PRIMARY KEY (id_utilizador_recomendacoes),
    UNIQUE (id_utilizador, id_recomendacao),
    FOREIGN KEY (id_utilizador) REFERENCES utilizador(id_utilizador)/*que restrições?*/
        ON DELETE SET NULL
        ON UPDATE CASCADE,  
    FOREIGN KEY (id_recomendacao) REFERENCES recomendacoes(id_recomendacao)/*que restrições?*/
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

CREATE TABLE recomendacoes_musica ( /*recomenda*/
    id_recomendacoes_musica SERIAL,
    id_recomendacao INT,
    id_musica INT,
    PRIMARY KEY (id_recomendacoes_musica), 
    FOREIGN KEY (id_musica) REFERENCES musica(id_musica)/*que restrições?*/
        ON DELETE SET NULL 
        ON UPDATE CASCADE,   
    FOREIGN KEY (id_recomendacao) REFERENCES recomendacoes(id_recomendacao)/*que restrições?*/
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

CREATE TABLE musica_album ( /*pertence*/ /*musica passa a single*/
    id_musica INT,
    id_album INT,
    PRIMARY KEY (id_musica, id_album), 
    FOREIGN KEY (id_musica) REFERENCES musica(id_musica)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (id_album) REFERENCES album(id_album)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TYPE tipo_reacao_enum AS ENUM ('like', 'dislike');

CREATE TABLE likes ( /*musica_utilizador*/
    id_like SERIAL,
    id_musica INT,
    id_utilizador INT,
    tipo_reacao tipo_reacao_enum NOT NULL,
    data_like TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (id_musica, id_utilizador),
    PRIMARY KEY (id_like), 
    FOREIGN KEY (id_musica) REFERENCES musica(id_musica)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (id_utilizador) REFERENCES utilizador(id_utilizador)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE favoritos ( /*musica_utilizador*/
    id_musica INT,
    id_utilizador INT,
    data_favorito TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_musica, id_utilizador), 
    FOREIGN KEY (id_musica) REFERENCES musica(id_musica)
        ON DELETE CASCADE
        ON UPDATE CASCADE,    
    FOREIGN KEY (id_utilizador) REFERENCES utilizador(id_utilizador)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE utilizador_playlist ( /*pode_ter*/
    id_utilizador INT,
    id_playlist INT,
    PRIMARY KEY (id_utilizador, id_playlist),
    FOREIGN KEY (id_utilizador) REFERENCES utilizador(id_utilizador)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (id_playlist) REFERENCES playlist(id_playlist)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE utilizador_artista ( /*segue*/
    id_utilizador INT,
    id_artista INT,    
    PRIMARY KEY (id_utilizador, id_artista),
    FOREIGN KEY (id_utilizador) REFERENCES utilizador(id_utilizador)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (id_artista) REFERENCES artista(id_artista)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE playlist_musica ( /*contem*/
    id_playlist INT,
    id_musica INT,
    PRIMARY KEY (id_playlist, id_musica),
    FOREIGN KEY (id_playlist) REFERENCES playlist(id_playlist)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (id_musica) REFERENCES musica(id_musica) 
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE artista_musica ( /*produz*/
    id_artista INT,
    id_musica INT,
    PRIMARY KEY (id_artista, id_musica),
    FOREIGN KEY (id_artista) REFERENCES artista(id_artista) 
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (id_musica) REFERENCES musica(id_musica)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE artista_album ( /*realiza*/
    id_artista INT,
    id_album INT,
    PRIMARY KEY (id_artista, id_album),
    FOREIGN KEY (id_artista) REFERENCES artista(id_artista)  
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (id_album) REFERENCES album(id_album)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE utilizador_subscricao ( /*possui*/
    id_utilizador INT,
    id_subscricao INT,
    PRIMARY KEY (id_utilizador, id_subscricao),
    FOREIGN KEY (id_utilizador) REFERENCES utilizador(id_utilizador) 
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (id_subscricao) REFERENCES subscricao(id_subscricao)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);