--Utente                (_Username_, Email, PasswordHash, NomeVisualizzato, Bio,
--                       DataNascita, DataRegistrazione, Privato, Verificato)
--
--Follow                (_FKUtenteFollower_, _FKUtenteSeguito_,
--                       DataRichiesta, Stato)
--
--Post                  (_IdPost_, Didascalia, DataOraPubblicazione, Luogo, Visibilita,
--                       FKUtenteAutore)
--
--ContenutoMultimediale (_FKIdPost_, _Ordine_, Tipo, URL, DurataSecondi)
--
--Hashtag               (_Testo_)
--
--PostHashtag           (_FKIdPost_, _FKHashtag_)
--
--MiPiace               (_FKUsername_, _FKIdPost_, DataOra)
--
--Menzione              (_FKIdPost_, _FKUsername_)
--
--Commento              (_IdCommento_, Testo, DataOra,
--                       FKUserAutore,
--                       FKIdPostCommentoPadre,
--                       FKIdCommentoPadre)

CREATE TABLE Utente (
    Username           VARCHAR(30)  PRIMARY KEY,
    Email              VARCHAR(100) NOT NULL UNIQUE,
    PasswordHash       CHAR(60)     NOT NULL,
    NomeVisualizzato   VARCHAR(50)  NOT NULL,
    Bio                VARCHAR(150),
    DataNascita        DATE         NOT NULL,
    DataRegistrazione  DATE         NOT NULL,
    Privato            BOOLEAN      NOT NULL DEFAULT FALSE,
    Verificato         BOOLEAN      NOT NULL DEFAULT FALSE
);

CREATE TABLE Follow (
    Follower       VARCHAR(30) NOT NULL,
    Seguito        VARCHAR(30) NOT NULL,
    DataRichiesta  DATETIME    NOT NULL,
    Stato          VARCHAR(10) NOT NULL DEFAULT 'accettata' CHECK (Stato IN ('in attesa','accettata')),
    PRIMARY KEY (Follower, Seguito),
    FOREIGN KEY (Follower) REFERENCES Utente(Username),
    FOREIGN KEY (Seguito)  REFERENCES Utente(Username),
    CONSTRAINT chk_no_autofollow CHECK (Follower <> Seguito)
);

CREATE TABLE Post (
    IdPost                INT           AUTO_INCREMENT PRIMARY KEY,
    Didascalia            VARCHAR(2200),
    DataOraPubblicazione  DATETIME      NOT NULL,
    Luogo                 VARCHAR(100),
    Visibilita            VARCHAR(12)   NOT NULL DEFAULT 'pubblico' CHECK (Visibilita IN ('pubblico','follower')),
    Autore                VARCHAR(30)   NOT NULL,
    FOREIGN KEY (Autore) REFERENCES Utente(Username),
);

CREATE TABLE ContenutoMultimediale (
    IdPost         INT          NOT NULL,
    Ordine         TINYINT      NOT NULL CHECK (Ordine BETWEEN 1 AND 10),
    Tipo           VARCHAR(5)   NOT NULL,
    URL            VARCHAR(255) NOT NULL,
    DurataSecondi  SMALLINT,
    PRIMARY KEY (IdPost, Ordine),
    FOREIGN KEY (IdPost) REFERENCES Post(IdPost)
);

CREATE TABLE Hashtag (
    Testo  VARCHAR(50) PRIMARY KEY
);

CREATE TABLE PostHashtag (
    IdPost  INT         NOT NULL,
    Testo   VARCHAR(50) NOT NULL,
    PRIMARY KEY (IdPost, Testo),
    FOREIGN KEY (IdPost) REFERENCES Post(IdPost),
    FOREIGN KEY (Testo)  REFERENCES Hashtag(Testo)
);

CREATE TABLE MiPiace (
    Username  VARCHAR(30) NOT NULL,
    IdPost    INT         NOT NULL,
    DataOra   DATETIME    NOT NULL,
    PRIMARY KEY (Username, IdPost),
    FOREIGN KEY (Username) REFERENCES Utente(Username),
    FOREIGN KEY (IdPost)   REFERENCES Post(IdPost)
);

CREATE TABLE Menzione (
    IdPost    INT         NOT NULL,
    Username  VARCHAR(30) NOT NULL,
    PRIMARY KEY (IdPost, Username),
    FOREIGN KEY (IdPost)   REFERENCES Post(IdPost),
    FOREIGN KEY (Username) REFERENCES Utente(Username)
);

CREATE TABLE Commento (
    IdCommento       INT           AUTO_INCREMENT PRIMARY KEY,
    Testo            VARCHAR(500)  NOT NULL,
    DataOra          DATETIME      NOT NULL,
    Autore           VARCHAR(30)   NOT NULL,
    IdPost           INT           NOT NULL,
    IdCommentoPadre  INT,
    -- destinazione della FK composta: ogni commento e' legato al suo post
    UNIQUE (IdCommento, IdPost),
    FOREIGN KEY (Autore) REFERENCES Utente(Username),
    FOREIGN KEY (IdPost) REFERENCES Post(IdPost),
    -- una risposta deve riferirsi a un commento dello stesso post
    FOREIGN KEY (IdCommentoPadre, IdPost) REFERENCES Commento(IdCommento, IdPost)
);