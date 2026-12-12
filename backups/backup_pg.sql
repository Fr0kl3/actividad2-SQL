--
-- PostgreSQL database dump
--

\restrict IrefJXIxuROpfgCTBrnPxaoEathcnEl64Lb5XBJGEWURcHoEquZaW9AErG7HF7J

-- Dumped from database version 15.20 (Debian 15.20-1.pgdg13+1)
-- Dumped by pg_dump version 15.20 (Debian 15.20-1.pgdg13+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: pgaudit; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgaudit WITH SCHEMA public;


--
-- Name: EXTENSION pgaudit; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION pgaudit IS 'provides auditing functionality';


--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: usuarios; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.usuarios (
    id integer NOT NULL,
    nombre character varying(50) NOT NULL,
    email_enc bytea NOT NULL,
    password character varying(100) NOT NULL
);


ALTER TABLE public.usuarios OWNER TO postgres;

--
-- Name: usuarios_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.usuarios_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.usuarios_id_seq OWNER TO postgres;

--
-- Name: usuarios_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.usuarios_id_seq OWNED BY public.usuarios.id;


--
-- Name: usuarios id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios ALTER COLUMN id SET DEFAULT nextval('public.usuarios_id_seq'::regclass);


--
-- Data for Name: usuarios; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.usuarios VALUES (1, 'alice', '\xc30d04070302e975ebb5ee86354079d24201d66f8bc0a5796eecfbe1b4a233645bf1e95f66e529e913c8242ddb499a1457ecfb607eba1a545cd2741ab7200b51fb7071e8cd8137ad7e21e1f1512bef09460ac0', '$2a$06$KESKvyuDYrRocAc0s8HGX.zSXpVjx/tanTRd.2poemxoeQoOWlAta');
INSERT INTO public.usuarios VALUES (2, 'bob', '\xc30d04070302c19c506f5cc813d67dd24001028f0700e9503c66dd97cbbfff34fd4b98ad5d0ce35c9dfaea14524a6d31d359668cf2adfcce271200f05b090bb857059b601e6a2e34e16666ce9eccf68ad7', '$2a$06$LSGj5rdZ/Zrm8vwgHCR89.p1ZUZ1m./aiuSWLCSefJ1HEc34nf9ee');
INSERT INTO public.usuarios VALUES (3, 'carol', '\xc30d040703026949d9a65628c51976d2420198cd3575376f44c7c83835516535cf642ac5699dc807882a083a39ae2201bc50b4e57a00dab99b8e148efca82e8e77951f19e0192efb56d0b9ebaf62234af61f0d', '$2a$06$fVKuG1pZ1d9Zo8YzAEQMmeI1zzZBphEGiP3MQtziyy/EjPvVHHGTm');


--
-- Name: usuarios_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.usuarios_id_seq', 3, true);


--
-- Name: usuarios usuarios_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_pkey PRIMARY KEY (id);


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: pg_database_owner
--

REVOKE USAGE ON SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO appuser;


--
-- Name: TABLE usuarios; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.usuarios TO appuser;


--
-- Name: SEQUENCE usuarios_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT,USAGE ON SEQUENCE public.usuarios_id_seq TO appuser;


--
-- PostgreSQL database dump complete
--

\unrestrict IrefJXIxuROpfgCTBrnPxaoEathcnEl64Lb5XBJGEWURcHoEquZaW9AErG7HF7J

