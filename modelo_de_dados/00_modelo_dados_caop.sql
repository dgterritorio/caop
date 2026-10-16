-- Script para executar via psql. Se executar via Editor SQL (PgAdmin4 ou dbeaver)

--Criar base de dados

CREATE DATABASE caop WITH ENCODING 'UTF8' LC_COLLATE='pt_PT.UTF-8' LC_CTYPE='pt_PT.UTF-8' TEMPLATE='template0';

-- Connectar à base de dados recém criada

\c caop

-- Instalacao de extensoes
CREATE EXTENSION IF NOT EXISTS postgis; -- Adiciona todas as funções espaciais
CREATE EXTENSION IF NOT EXISTS "uuid-ossp"; -- Adiciona objectos DO tipo uuid e repsectivas funções para identificadores


-- Schema para guardar lista de valores a usar nas tabelas editáveis
CREATE SCHEMA dominios;
COMMENT ON SCHEMA dominios IS 'Schema para guardar lista de valores a usar nas tabelas editáveis';

CREATE TABLE dominios.tipo_fonte (
	identificador varchar(3) PRIMARY KEY,
	nome varchar(100),
	descricao VARCHAR NOT NULL
);

COMMENT ON TABLE dominios.tipo_fonte IS 'TP. Tipo de fonte utilizada para definir um troço representado na Carta Administrativa Oficial de Portugal.';

CREATE TABLE dominios.significado_linha (
	identificador varchar(3) PRIMARY KEY,
	nome VARCHAR(100) NOT NULL,
	descricao VARCHAR NOT NULL
);

COMMENT ON TABLE dominios.significado_linha IS 'MOL. Identificação da linha de acordo com a relação com a fronteira entre terra e água nas áreas adjacentes';

CREATE TABLE dominios.estado_limite_administrativo(
	identificador varchar(3) PRIMARY KEY,
	nome VARCHAR(100) NOT NULL,
	descricao VARCHAR NOT NULL);

COMMENT ON TABLE dominios.significado_linha IS 'BST. Descrição do estado de aceitação oficial do troço de limite ao qual pertence o troço';

CREATE TABLE dominios.nivel_limite_administrativo (
	identificador varchar(3) PRIMARY KEY,
	nome VARCHAR(100) NOT NULL,
	descricao VARCHAR NOT NULL
	nome_en VARCHAR(100) NOT NULL);

COMMENT ON TABLE dominios.nivel_limite_administrativo IS 'USE. Níveis de administração segundo a hierarquia administrativa nacional';

CREATE TABLE dominios.tipo_area_administrativa (
	identificador varchar(3) PRIMARY KEY,
	nome VARCHAR(100) NOT NULL,
	descricao VARCHAR NOT NULL),
	ebm_name VARCHAR(100) NOT NULL;

COMMENT ON TABLE dominios.nivel_limite_administrativo IS 'TAA. Tipo de área administrativa de acordo com a distribuição administrativa do território nacional';

CREATE TABLE dominios.caracteres_identificadores_pais (
	identificador varchar(5) PRIMARY KEY,
	nome VARCHAR(100) NOT NULL,
	descricao VARCHAR NOT NULL);

COMMENT ON TABLE dominios.nivel_limite_administrativo IS 'ICC. Identificação do(s) país(es) responsável(eis) pelo troço de limite através do código de dois caracteres, da mesma forma que foi definido pelo EuroBoundaryMap';

CREATE TABLE dominios.tipo_sede_administrativa (
	identificador varchar(1) PRIMARY KEY,
	nome VARCHAR(100) NOT NULL,
	descricao VARCHAR NOT NULL);

COMMENT ON TABLE dominios.tipo_sede_administrativa IS 'ROA. Tipo para o Residence of Autorithy. Sedes de Distrito, Sede de Concelho, Sede de Freguesia';


-- Schema com as tabelas de base, editáveis e sob versionamento
CREATE SCHEMA base;
COMMENT ON SCHEMA base IS 'Schema com as tabelas de base, editáveis e sob versionamento';

CREATE TABLE base.nuts1 (
identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(),
codigo varchar(3) UNIQUE NOT NULL,
nome varchar UNIQUE NOT NULL
);

CREATE TABLE base.nuts2 (
identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(), 
codigo varchar(4) UNIQUE NOT NULL,
nome varchar UNIQUE NOT NULL,
nuts1_cod varchar(3) REFERENCES base.nuts1(codigo) NOT NULL
);

CREATE TABLE base.nuts3 (
identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(),
codigo varchar(5) UNIQUE NOT NULL,
nome varchar UNIQUE NOT NULL,
nuts2_cod varchar(4) REFERENCES base.nuts2(codigo) NOT NULL
);

CREATE TABLE base.distrito_ilha (
identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(), 
codigo varchar(2) UNIQUE NOT NULL, -- equivalente ao dt ou di
nome varchar NOT NULL,
nuts1_cod varchar(3) REFERENCES base.nuts1(codigo) NOT NULL
);

CREATE TABLE base.municipio (
identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(), 
codigo varchar(4) UNIQUE NOT NULL, -- equivalente ao dtmn ou dico
nome VARCHAR NOT NULL,
distrito_cod varchar(2) REFERENCES base.distrito_ilha(codigo) NOT NULL,
nuts3_cod varchar(5) REFERENCES base.nuts3(codigo) NOT NULL
);


ALTER TABLE base.municipio
ADD CONSTRAINT dtmn_dt_compativeis CHECK (distrito_cod = LEFT(codigo, 2));

-- Tabela das entidades administratvas serve para guardar dois tipos diferentes de entidades
-- freguesias e outras entidades (e.g. espanha) sem ligação à tabela municipio
CREATE TABLE base.entidade_administrativa (
identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(), 
codigo VARCHAR(8) UNIQUE NOT NULL, -- para as freguesias equivale ao dicofre ou dtmnfr
nome VARCHAR UNIQUE NOT NULL,
municipio_cod VARCHAR(4) REFERENCES base.municipio(codigo)
);

-- contraint para verificar que o campo municipio_dico é preenchido quando a entidade se trata de uma freguesia e se é
-- coerente com o dicofre da freguesia

ALTER TABLE base.entidade_administrativa
ADD CONSTRAINT dtmnfr_dtmn_compativeis CHECK (CASE WHEN codigo IN ('97','98','99') THEN TRUE ELSE municipio_cod = LEFT(codigo, 4) end);

-- TABELAS GEOMÉTRICA
-- Globais
-- EPSG:4258

-- Tabela para guardar centroides das sedes de autoridade (Sedes de Distrito, Sedes de Concelho, Sedes de Freguesia)
-- A tabela foi desenhada para ser importada "facilmente" da tabela Toponimia da CartTop\RECART
-- No entanto, a coluna "valor_local_nomeado" tem de ser renomeada para "tipo_sede_autoridade"
-- Foi ainda adicionado um campo ebm_roa, para guardar os identificadores roa do euroboundaires
-- Actualmente, apenas existem dados até ao nível do concelho. Se se entender adicionar as sedes de freguesia
-- terá de ser solicitar a geração de códigos ROA ao euroBoundaries

CREATE TABLE base.sede_administrativa (
	identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(),
	tipo_sede_administrativa varchar(1) NOT NULL REFERENCES dominios.tipo_sede_administrativa(identificador),
	nome varchar(255) NOT NULL,
	ebm_roa VARCHAR(100),
	geometria geometry(POINT, 4258) NOT NULL
);

CREATE INDEX ON base.sede_administrativa USING gist(geometria);

-- TABELAS GEOMÉTRICA
-- Continente 
-- EPSG:3763

CREATE TABLE base.cont_troco (
	identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(),
	ea_direita VARCHAR(8) REFERENCES base.entidade_administrativa(codigo), -- será que é necessário ou podemos preencher à posteriori na tabela de exportação?
	ea_esquerda VARCHAR(8) REFERENCES base.entidade_administrativa(codigo), -- será que é necessário ou podemos preencher à posteriori na tabela de exportação?
	pais VARCHAR(5) REFERENCES dominios.caracteres_identificadores_pais(identificador), -- ICC
	estado_limite_admin VARCHAR(3) REFERENCES dominios.estado_limite_administrativo(identificador), --BST
	significado_linha VARCHAR(3) REFERENCES dominios.significado_linha(identificador), --MOL
	nivel_limite_admin VARCHAR(3) REFERENCES dominios.nivel_limite_administrativo(identificador), --USE
	troco_parente uuid, -- para guardar relacao com troco original em caso de cortes 
	             -- tem de ser criada uma referencia para os trocos apagados
	             -- vamos precisar de uma ferramenta especifica para fazer o split
	geometria geometry(LINESTRING, 3763)
);

CREATE INDEX ON base.cont_troco USING gist(geometria);

CREATE TABLE base.cont_centroide_ea ( 
	identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(),
	entidade_administrativa VARCHAR(8) REFERENCES base.entidade_administrativa(codigo),
	tipo_area_administrativa_id VARCHAR(3) REFERENCES dominios.tipo_area_administrativa(identificador),
	geometria geometry(POINT, 3763) NOT NULL
);

CREATE INDEX ON base.cont_centroide_ea USING gist(geometria);

-- Região Autónoma da Madeira
-- EPSG:5016

CREATE TABLE base.ram_troco (
	identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(),
	ea_direita VARCHAR(8) REFERENCES base.entidade_administrativa(codigo), -- será que é necessário ou podemos preencher à posteriori na tabela de exportação?
	ea_esquerda VARCHAR(8) REFERENCES base.entidade_administrativa(codigo), -- será que é necessário ou podemos preencher à posteriori na tabela de exportação?
	pais VARCHAR(5) REFERENCES dominios.caracteres_identificadores_pais(identificador), -- ICC
	estado_limite_admin VARCHAR(3) REFERENCES dominios.estado_limite_administrativo(identificador), --BST
	significado_linha VARCHAR(3) REFERENCES dominios.significado_linha(identificador), --MOL
	nivel_limite_admin VARCHAR(3) REFERENCES dominios.nivel_limite_administrativo(identificador), --USE
	troco_parente uuid, -- para guardar relacao com troco original em caso de cortes 
	             -- tem de ser criada uma referencia para os trocos apagados
	             -- vamos precisar de uma ferramenta especifica para fazer o split
	geometria geometry(LINESTRING, 5016)
);

CREATE INDEX ON base.ram_troco USING gist(geometria);

CREATE TABLE base.ram_centroide_ea ( 
	identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(),
	entidade_administrativa VARCHAR(8) REFERENCES base.entidade_administrativa(codigo),
	tipo_area_administrativa_id VARCHAR(3) REFERENCES dominios.tipo_area_administrativa(identificador),
	geometria geometry(POINT, 5016) NOT NULL
);

CREATE INDEX ON base.ram_centroide_ea USING gist(geometria);


-- Região Autónoma dos Açores
-- Grupo Ocidental EPSG:5014

CREATE TABLE base.raa_oci_troco (
	identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(),
	ea_direita VARCHAR(8) REFERENCES base.entidade_administrativa(codigo), -- será que é necessário ou podemos preencher à posteriori na tabela de exportação?
	ea_esquerda VARCHAR(8) REFERENCES base.entidade_administrativa(codigo), -- será que é necessário ou podemos preencher à posteriori na tabela de exportação?
	pais VARCHAR(5) REFERENCES dominios.caracteres_identificadores_pais(identificador), -- ICC
	estado_limite_admin VARCHAR(3) REFERENCES dominios.estado_limite_administrativo(identificador), --BST
	significado_linha VARCHAR(3) REFERENCES dominios.significado_linha(identificador), --MOL
	nivel_limite_admin VARCHAR(3) REFERENCES dominios.nivel_limite_administrativo(identificador), --USE
	troco_parente uuid, -- para guardar relacao com troco original em caso de cortes 
	             -- tem de ser criada uma referencia para os trocos apagados
	             -- vamos precisar de uma ferramenta especifica para fazer o split
	geometria geometry(LINESTRING, 5014)
);

CREATE INDEX ON base.raa_oci_troco USING gist(geometria);

CREATE TABLE base.raa_oci_centroide_ea ( 
	identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(),
	entidade_administrativa VARCHAR(8) REFERENCES base.entidade_administrativa(codigo),
	tipo_area_administrativa_id VARCHAR(3) REFERENCES dominios.tipo_area_administrativa(identificador),
	geometria geometry(POINT, 5014) NOT NULL
);

CREATE INDEX ON base.raa_oci_centroide_ea USING gist(geometria);

-- Região Autónoma dos Açores
-- Grupo Central e Oriental EPSG:5015

CREATE TABLE base.raa_cen_ori_troco (
	identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(),
	ea_direita VARCHAR(8) REFERENCES base.entidade_administrativa(codigo), -- será que é necessário ou podemos preencher à posteriori na tabela de exportação?
	ea_esquerda VARCHAR(8) REFERENCES base.entidade_administrativa(codigo), -- será que é necessário ou podemos preencher à posteriori na tabela de exportação?
	pais VARCHAR(5) REFERENCES dominios.caracteres_identificadores_pais(identificador), -- ICC
	estado_limite_admin VARCHAR(3) REFERENCES dominios.estado_limite_administrativo(identificador), --BST
	significado_linha VARCHAR(3) REFERENCES dominios.significado_linha(identificador), --MOL
	nivel_limite_admin VARCHAR(3) REFERENCES dominios.nivel_limite_administrativo(identificador), --USE
	troco_parente uuid, -- para guardar relacao com troco original em caso de cortes 
	             -- tem de ser criada uma referencia para os trocos apagados
	             -- vamos precisar de uma ferramenta especifica para fazer o split
	geometria geometry(LINESTRING, 5015)
);

CREATE INDEX ON base.raa_cen_ori_troco USING gist(geometria);

CREATE TABLE base.raa_cen_ori_centroide_ea ( 
	identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(),
	entidade_administrativa VARCHAR(8) REFERENCES base.entidade_administrativa(codigo),
	tipo_area_administrativa_id VARCHAR(3) REFERENCES dominios.tipo_area_administrativa(identificador),
	geometria geometry(POINT, 5015) NOT NULL
);

CREATE INDEX ON base.raa_cen_ori_centroide_ea USING gist(geometria);

-- FONTES

CREATE TABLE base.fonte (
	identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(),
	tipo_fonte varchar(3) REFERENCES dominios.tipo_fonte(identificador),
	descricao VARCHAR(255) NOT NULL,
	data date NOT NULL DEFAULT now(),
	observacoes VARCHAR,
	diploma VARCHAR(255)
);

CREATE TABLE base.lig_cont_troco_fonte (
	identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(),
	troco_id uuid REFERENCES base.cont_troco(identificador) ON DELETE CASCADE,
	fonte_id uuid REFERENCES base.fonte(identificador)
);

CREATE TABLE base.lig_ram_troco_fonte (
	identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(),
	troco_id uuid REFERENCES base.ram_troco(identificador) ON DELETE CASCADE,
	fonte_id uuid REFERENCES base.fonte(identificador)
);

CREATE TABLE base.lig_raa_oci_troco_fonte (
	identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(),
	troco_id uuid REFERENCES base.raa_oci_troco(identificador) ON DELETE CASCADE,
	fonte_id uuid REFERENCES base.fonte(identificador)
);

CREATE TABLE base.lig_raa_cen_ori_troco_fonte (
	identificador uuid PRIMARY KEY DEFAULT uuid_generate_v1mc(),
	troco_id uuid REFERENCES base.raa_cen_ori_troco(identificador) ON DELETE CASCADE,
	fonte_id uuid REFERENCES base.fonte(identificador)
);

-- garantir que não há duplicados nas ligações entre os troços e as fontes
ALTER TABLE IF EXISTS base.lig_cont_troco_fonte
    ADD CONSTRAINT inexistencia_de_duplicados_cont UNIQUE (troco_id, fonte_id);

ALTER TABLE IF EXISTS base.lig_ram_troco_fonte
    ADD CONSTRAINT inexistencia_de_duplicados_ram UNIQUE (troco_id, fonte_id);

ALTER TABLE IF EXISTS base.lig_raa_cen_ori_troco_fonte
    ADD CONSTRAINT inexistencia_de_duplicados_raa_cen_ori UNIQUE (troco_id, fonte_id);

ALTER TABLE IF EXISTS base.lig_raa_oci_troco_fonte
    ADD CONSTRAINT inexistencia_de_duplicados_raa_oci UNIQUE (troco_id, fonte_id);

-- Evitar a execução da constraint ignorando adicionar a linha em questão.

CREATE OR REPLACE FUNCTION base.ignore_conflicting_insert()
RETURNS trigger AS $$
BEGIN
    -- Verificar se a combinação (troco_id, fonte_id) já existe
    IF EXISTS (
        SELECT 1
        FROM base.lig_cont_troco_fonte
        WHERE troco_id = NEW.troco_id
          AND fonte_id = NEW.fonte_id
    ) THEN
        -- Devolve NULL para ignorar o insert
        RETURN NULL;
    END IF;

    RETURN NEW; -- executa o insert
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_ignore_conflicting_insert
BEFORE INSERT ON base.lig_cont_troco_fonte,
FOR EACH ROW
EXECUTE FUNCTION base.ignore_conflicting_insert();

CREATE SCHEMA VERSIONING;

-- Ideia, adicionar um genero de tag, com uma data especifica para guardar as releases.
-- basicamente uma release é a base de dados um determinado instante, guardar essa data com uma descrições
-- pode ser o suficiente para recuperar/recriar/visualizar a base de dados naquele instante

CREATE TABLE VERSIONING.versoes (
	versao VARCHAR(8) PRIMARY KEY,
	descricao VARCHAR(255) NOT NULL,
	data_hora timestamp NOT NULL DEFAULT now(),
	data_publicação timestamp
);

-- TODO: ATENCAO As permissões têm de correr depois da criaçao das tabelas de versionamento, caso contrário não terão efeito

-- Criar grupos de utilizadores
CREATE ROLE administrador; -- sugiro este papel para aqueles que tenham de alterar por exemplo a tabela das entidades
CREATE ROLE editor;
CREATE ROLE visualizador;

-- Permissões ao nivel do administrador
GRANT ALL ON DATABASE caop TO administrador;
GRANT ALL ON SCHEMA dominios, base, versioning, public,trocos_arquivo, euroboundaries, temp TO administrador;
GRANT ALL ON ALL TABLES IN SCHEMA dominios, base, VERSIONING,trocos_arquivo, euroboundaries TO administrador;
GRANT ALL ON ALL SEQUENCES IN SCHEMA dominios, base, VERSIONING,trocos_arquivo, euroboundaries TO administrador;
GRANT editor, visualizador TO administrador WITH ADMIN OPTION;
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE public.qgis_projects TO administrador WITH GRANT OPTION;

-- Permissões ao nível do editor
GRANT CONNECT, TEMPORARY ON DATABASE caop TO editor;
GRANT USAGE ON SCHEMA dominios, base, VERSIONING, master TO editor;
GRANT SELECT ON ALL TABLES IN SCHEMA dominios, base, VERSIONING, master TO editor;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE 
	base.cont_centroide_ea, base.ram_centroide_ea, base.raa_oci_centroide_ea, base.raa_cen_ori_centroide_ea,
	base.fonte,
	base.cont_troco, base.ram_troco, base.raa_cen_ori_troco, base.raa_oci_troco,
	base.lig_cont_troco_fonte, base.lig_ram_troco_fonte, base.lig_raa_oci_troco_fonte, base.lig_raa_cen_ori_troco_fonte,
	base.entidade_administrativa , base.municipio TO editor;
GRANT SELECT, INSERT, TRUNCATE ON TABLE master.cont_poligonos_temp TO editor;
GRANT SELECT, INSERT ON ALL TABLES IN SCHEMA VERSIONING TO editor;
GRANT ALL ON ALL SEQUENCES IN SCHEMA VERSIONING TO editor;
GRANT visualizador TO editor;
GRANT SELECT ON TABLE public.qgis_projects TO editor;

-- Permissões ao nivel do visualizador
GRANT CONNECT ON DATABASE caop TO visualizador;
GRANT USAGE ON SCHEMA dominios, base, VERSIONING, trocos_arquivo TO visualizador;
GRANT SELECT ON ALL TABLES IN SCHEMA dominios, base, VERSIONING, master, trocos_arquivo TO visualizador;
GRANT SELECT ON TABLE public.qgis_projects TO visualizador;
