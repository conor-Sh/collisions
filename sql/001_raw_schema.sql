CREATE SCHEMA IF NOT EXISTS raw;

CREATE TABLE IF NOT EXISTS raw.collisions(
    source_year             smallint NOT NULL,
    source_file             text NOT NULL,
    source_sha256           text NOT NULL,
    loaded_at timestamptz    NOT NULL DEFAULT now(),
   
    a_year         text,
    a_ref          text NOT NULL,
    a_type         text,
    a_veh          text,
    a_cas          text,
    a_wkday        text,
    a_day          text,
    a_month        text,
    a_hour         text,
    a_min          text,
    a_gd1          text,
    a_gd2          text,
    a_ctype        text,
    a_speed        text,
    a_jdet         text,
    a_jcont        text,
    a_pedhum       text,
    a_pedphys      text,
    a_light        text,
    a_weat         text,
    a_roadsc       text,
    a_speccs       text,
    a_chaz         text,
    a_scene        text,
    a_dcu          text,
    a_district     text,

    PRIMARY KEY (source_year, a_ref)
);
CREATE TABLE IF NOT EXISTS raw.casualties(
    source_year             smallint NOT NULL,
    source_file             text NOT NULL,
    source_sha256           text NOT NULL,
    loaded_at timestamptz    NOT NULL DEFAULT now(),
   
    a_year         text,
    a_ref          text NOT NULL,
    v_id           text,
    c_id          text NOT NULL,
    c_class          text,
    c_sex        text,
    c_agegroup          text,
    c_sever        text,
    c_loc         text,
    c_move          text,
    c_school          text,
    c_pcv          text,
    c_pedinj        text,
    c_vtype        text,

    PRIMARY KEY (source_year, a_ref, c_id)
);

CREATE TABLE IF NOT EXISTS raw.vehicles(
    source_year             smallint NOT NULL,
    source_file             text NOT NULL,
    source_sha256           text NOT NULL,
    loaded_at timestamptz    NOT NULL DEFAULT now(),

    a_year         text,
    a_ref          text NOT NULL,
    v_id           text,
    v_type         text,
    v_tow         text,
    v_man         text,
    v_loc         text,
    v_junc         text,
    v_skid         text,
    v_hit         text,
    v_leave         text,
    v_hitoff         text,
    v_impact         text,
    v_sex         text,
    v_agegroup         text,
    v_hitr         text,
    v_forreg         text,

    PRIMARY KEY (source_year, a_ref, v_id)
);

CREATE TABLE IF NOT EXISTS raw.ingest_runs(
    run_id          bigserial PRIMARY KEY,
    started_at      timestamptz not null default now(),
    finished_at     timestamptz,
    current_status  text not null,
    target_table   text not null,
    source_year    smallint not null,
    source_file    text not null,
    source_sha256  text not null,
    rows_read      integer,
    rows_loaded    integer,
    error_message  text
);

