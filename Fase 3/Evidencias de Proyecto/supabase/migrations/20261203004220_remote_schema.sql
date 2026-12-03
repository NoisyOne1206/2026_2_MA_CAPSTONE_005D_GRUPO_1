SET local check_function_bodies = off;

ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" REVOKE ALL ON SEQUENCES FROM "anon";

ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" REVOKE ALL ON SEQUENCES FROM "authenticated";

ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" REVOKE ALL ON SEQUENCES FROM "service_role";

ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" REVOKE ALL ON FUNCTIONS FROM "anon";

ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" REVOKE ALL ON FUNCTIONS FROM "authenticated";

ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" REVOKE ALL ON FUNCTIONS FROM "service_role";

ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" REVOKE ALL ON TABLES FROM "anon";

ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" REVOKE ALL ON TABLES FROM "authenticated";

CREATE EXTENSION "pg_cron";

CREATE EXTENSION "pg_net" SCHEMA "public";

CREATE TABLE "public"."engine_diagnostics" (
  "id"               uuid                     NOT NULL DEFAULT gen_random_uuid(),
  "user_id"          uuid                     NOT NULL,
  "family_id"        text                     NOT NULL,
  "veredicto"        text                     NOT NULL,
  "nis_medio"        numeric(8,4),
  "innovacion_media" numeric(8,5),
  "factor_conforme"  numeric(6,3),
  "fuerza_kg"        numeric(7,2),
  "computed_at"      timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "engine_diagnostics_pkey" PRIMARY KEY (id),
  CONSTRAINT "engine_diagnostics_veredicto_check"
    CHECK ((veredicto = ANY (ARRAY['calibrado'::text, 'ruido_subestimado'::text, 'ruido_sobrestimado'::text, 'sesgo_sistematico'::text, 'datos_insuficientes'::text])))
);

ALTER TABLE "public"."engine_diagnostics"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."engine_diagnostics" FROM "anon";

CREATE TABLE "public"."exercise_family" (
  "id" text NOT NULL,
  CONSTRAINT "exercise_family_pkey" PRIMARY KEY (id)
);

ALTER TABLE "public"."exercise_family"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."exercise_family" FROM "anon";

CREATE TABLE "public"."exercise_set" (
  "id"                  uuid         NOT NULL DEFAULT gen_random_uuid(),
  "session_id"          uuid         NOT NULL,
  "exercise_id"         text         NOT NULL,
  "set_index"           smallint     NOT NULL,
  "weight_input"        numeric(6,2) NOT NULL,
  "reps"                smallint     NOT NULL,
  "rir_reported"        smallint,
  "side"                text,
  "input_method"        text         NOT NULL DEFAULT 'voz'::text,
  "voice_confidence"    numeric(4,3),
  "weight_effective_kg" numeric(7,2),
  "rir_corrected"       numeric(4,2),
  "e1rm_estimate"       numeric(7,2),
  "e1rm_ci_low"         numeric(7,2),
  "e1rm_ci_high"        numeric(7,2),
  "substituted_from"    text,
  CONSTRAINT "ck_reps" CHECK (((reps >= 1) AND (reps <= 100))),
  CONSTRAINT "ck_rir" CHECK (((rir_reported IS NULL) OR ((rir_reported >= 0) AND (rir_reported <= 10)))),
  CONSTRAINT "ck_weight" CHECK ((weight_input >= (0)::numeric)),
  CONSTRAINT "exercise_set_input_method_check" CHECK ((input_method = ANY (ARRAY['voz'::text, 'manual'::text]))),
  CONSTRAINT "exercise_set_pkey" PRIMARY KEY (id),
  CONSTRAINT "exercise_set_session_id_exercise_id_set_index_side_key" UNIQUE (session_id, exercise_id, set_index, side),
  CONSTRAINT "exercise_set_side_check" CHECK ((side = ANY (ARRAY['bilateral'::text, 'izq'::text, 'der'::text])))
);

ALTER TABLE "public"."exercise_set"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."exercise_set" FROM "anon";

CREATE TABLE "public"."exercise_substitute" (
  "exercise_id"   text NOT NULL,
  "substitute_id" text NOT NULL,
  CONSTRAINT "ck_sub_distinct" CHECK ((exercise_id <> substitute_id)),
  CONSTRAINT "exercise_substitute_pkey" PRIMARY KEY (exercise_id, substitute_id)
);

ALTER TABLE "public"."exercise_substitute"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."exercise_substitute" FROM "anon";

CREATE TABLE "public"."exercise" (
  "id"            text   NOT NULL,
  "name_es_cl"    text,
  "name_en"       text   NOT NULL,
  "voice_aliases" text[] NOT NULL DEFAULT '{}'::text[],
  CONSTRAINT "exercise_pkey" PRIMARY KEY (id)
);

ALTER TABLE "public"."exercise"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."exercise" FROM "anon";

CREATE TABLE "public"."family_delta_drift" (
  "family_id"       text                     NOT NULL,
  "delta_posterior" numeric(6,4)             NOT NULL,
  "delta_prior"     numeric(6,4)             NOT NULL,
  "z_score"         numeric(6,3)             NOT NULL,
  "n_users"         integer                  NOT NULL,
  "computed_at"     timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "family_delta_drift_pkey" PRIMARY KEY (family_id)
);

ALTER TABLE "public"."family_delta_drift"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."family_delta_drift" FROM "anon", "authenticated";

CREATE TABLE "public"."gym_equipment_profile" (
  "id"               uuid         NOT NULL DEFAULT gen_random_uuid(),
  "user_id"          uuid         NOT NULL,
  "nombre"           text         NOT NULL,
  "fabricante"       text,
  "pulley_ratio"     numeric(3,1),
  "smith_bar_kg"     numeric(5,2),
  "dumbbell_step_kg" numeric(4,2) NOT NULL DEFAULT 2.0,
  "plate_min_kg"     numeric(4,2) NOT NULL DEFAULT 1.25,
  "is_default"       boolean      NOT NULL DEFAULT false,
  CONSTRAINT "gym_equipment_profile_pkey" PRIMARY KEY (id)
);

ALTER TABLE "public"."gym_equipment_profile"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."gym_equipment_profile" FROM "anon";

CREATE TABLE "public"."i18n_label" (
  "domain" text NOT NULL,
  "code"   text NOT NULL,
  "locale" text NOT NULL DEFAULT 'es-CL'::text,
  "label"  text NOT NULL,
  CONSTRAINT "i18n_label_pkey" PRIMARY KEY (DOMAIN, code, LOCALE)
);

ALTER TABLE "public"."i18n_label"
  ENABLE ROW LEVEL SECURITY;

CREATE TABLE "public"."muscle_group_region" ();

ALTER TABLE "public"."muscle_group_region"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."muscle_group_region" FROM "anon";

CREATE TABLE "public"."pattern_category" ();

ALTER TABLE "public"."pattern_category"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."pattern_category" FROM "anon";

CREATE TABLE "public"."sealed_plan" (
  "id"             uuid                     NOT NULL DEFAULT gen_random_uuid(),
  "user_id"        uuid                     NOT NULL,
  "valid_from"     timestamp with time zone NOT NULL DEFAULT now(),
  "valid_until"    timestamp with time zone NOT NULL,
  "plan"           jsonb                    NOT NULL,
  "engine_version" text                     NOT NULL,
  "node_count"     integer                  NOT NULL,
  "created_at"     timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "ck_plan_window" CHECK ((valid_until > valid_from)),
  CONSTRAINT "sealed_plan_pkey" PRIMARY KEY (id)
);

ALTER TABLE "public"."sealed_plan"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."sealed_plan" FROM "anon";

CREATE TABLE "public"."session_template" (
  "id"          uuid                     NOT NULL DEFAULT gen_random_uuid(),
  "user_id"     uuid                     NOT NULL,
  "nombre"      text                     NOT NULL,
  "orden"       smallint                 NOT NULL,
  "exercise_id" text[]                   NOT NULL,
  "series"      jsonb                    NOT NULL,
  "is_active"   boolean                  NOT NULL DEFAULT true,
  "created_at"  timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "ck_template_no_vacia"
    CHECK
    (((array_length(exercise_id, 1) >= 1) AND (array_length(exercise_id, 1) <= 12) AND ((jsonb_typeof(series) = 'object'::text) OR ((jsonb_typeof(series) = 'array'::text) AND
    (jsonb_array_length(series) <= 8))))),
  CONSTRAINT "session_template_pkey" PRIMARY KEY (id)
);

ALTER TABLE "public"."session_template"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."session_template" FROM "anon";

CREATE TABLE "public"."user_exercise_state" (
  "user_id"        uuid                     NOT NULL,
  "family_id"      text                     NOT NULL,
  "x_fitness"      numeric(8,4)             NOT NULL,
  "x_fatigue"      numeric(8,4)             NOT NULL,
  "covariance"     jsonb                    NOT NULL,
  "n_observations" integer                  NOT NULL DEFAULT 0,
  "last_updated"   timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "user_exercise_state_pkey" PRIMARY KEY (user_id, family_id)
);

ALTER TABLE "public"."user_exercise_state"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."user_exercise_state" FROM "anon";

CREATE TABLE "public"."user_profile" (
  "user_id"                      uuid                     NOT NULL,
  "sexo"                         text,
  "fecha_nacimiento"             date,
  "peso_corporal_kg"             numeric(5,2),
  "experiencia"                  text,
  "objetivo"                     text,
  "created_at"                   timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at"                   timestamp with time zone NOT NULL DEFAULT now(),
  "nombre"                       text,
  "estatura_cm"                  numeric(4,1),
  "lesion_estado"                text,
  "lesion_zonas"                 text[]                   NOT NULL DEFAULT '{}'::text[],
  "lesion_declarada_en"          timestamp with time zone,
  "consentimiento_salud_version" text,
  "consentimiento_salud_en"      timestamp with time zone,
  CONSTRAINT "ck_perfil_estatura" CHECK (((estatura_cm IS NULL) OR ((estatura_cm >= (100)::numeric) AND (estatura_cm <= (250)::numeric)))),
  CONSTRAINT "ck_perfil_lesion_codigos"
    CHECK
    ((lesion_zonas <@ ARRAY['cuello'::text, 'hombro'::text, 'codo'::text, 'muneca'::text, 'espalda_alta'::text, 'espalda_baja'::text, 'cadera'::text, 'rodilla'::text,
    'tobillo'::text])),
  CONSTRAINT "ck_perfil_lesion_estado" CHECK (((lesion_estado IS NULL) OR (lesion_estado = ANY (ARRAY['ninguna'::text, 'declaradas'::text, 'no_indica'::text])))),
  CONSTRAINT "ck_perfil_lesion_zonas" CHECK (((lesion_estado IS NULL) OR ((lesion_estado = 'declaradas'::text) = (cardinality(lesion_zonas) > 0)))),
  CONSTRAINT "ck_perfil_nombre" CHECK (((nombre IS NULL) OR ((char_length(btrim(nombre)) >= 1) AND (char_length(btrim(nombre)) <= 40)))),
  CONSTRAINT "user_profile_experiencia_check" CHECK ((experiencia = ANY (ARRAY['novato'::text, 'intermedio'::text, 'avanzado'::text]))),
  CONSTRAINT "user_profile_objetivo_check" CHECK ((objetivo = ANY (ARRAY['fuerza'::text, 'hipertrofia'::text, 'mixto'::text]))),
  CONSTRAINT "user_profile_pkey" PRIMARY KEY (user_id),
  CONSTRAINT "user_profile_sexo_check" CHECK ((sexo = ANY (ARRAY['m'::text, 'f'::text, 'x'::text])))
);

ALTER TABLE "public"."user_profile"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."user_profile" FROM "anon";

CREATE TABLE "public"."user_pulley_belief" (
  "user_id" uuid NOT NULL,
  "gym_id"  uuid NOT NULL
);

ALTER TABLE "public"."user_pulley_belief"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."user_pulley_belief" FROM "anon";

CREATE TABLE "public"."user_rir_bias" (
  "user_id"        uuid                     NOT NULL,
  "bias_mean"      numeric(4,2)             NOT NULL,
  "bias_variance"  numeric(5,3)             NOT NULL,
  "n_observations" integer                  NOT NULL DEFAULT 0,
  "last_updated"   timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "ck_bias_range" CHECK (((bias_mean >= ('-2'::integer)::numeric) AND (bias_mean <= (8)::numeric))),
  CONSTRAINT "user_rir_bias_pkey" PRIMARY KEY (user_id)
);

ALTER TABLE "public"."user_rir_bias"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."user_rir_bias" FROM "anon";

CREATE TABLE "public"."workout_session" (
  "id"         uuid                     NOT NULL DEFAULT gen_random_uuid(),
  "user_id"    uuid                     NOT NULL,
  "gym_id"     uuid,
  "started_at" timestamp with time zone NOT NULL,
  "ended_at"   timestamp with time zone,
  "plan_id"    uuid,
  "synced_at"  timestamp with time zone,
  CONSTRAINT "workout_session_pkey" PRIMARY KEY (id)
);

ALTER TABLE "public"."workout_session"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."workout_session" FROM "anon";

CREATE TYPE "public"."calidad_cociente" AS ENUM (
  'referencia',
  'revisada_por_pares',
  'normativa',
  'estimacion_propia',
  'sin_dato'
);

CREATE TYPE "public"."categoria_balance" AS ENUM (
  'empuje',
  'traccion',
  'rodilla',
  'cadera',
  'tronco',
  'otro'
);

CREATE TYPE "public"."clase_maquina" AS ENUM (
  'polea_dedicada',
  'polea_funcional',
  'polea_indeterminada'
);

ALTER TABLE "public"."user_pulley_belief"
  ADD COLUMN "clase" public.clase_maquina NOT NULL;

ALTER TABLE "public"."user_pulley_belief"
  ADD COLUMN "probabilidad" numeric(6,5)[] NOT NULL;

ALTER TABLE "public"."user_pulley_belief"
  ADD COLUMN "n_evidencias" integer NOT NULL DEFAULT 0;

ALTER TABLE "public"."user_pulley_belief"
  ADD COLUMN "modal" smallint;

ALTER TABLE "public"."user_pulley_belief"
  ADD COLUMN "concluyente" boolean NOT NULL DEFAULT false;

ALTER TABLE "public"."user_pulley_belief"
  ADD COLUMN "declarada" boolean NOT NULL DEFAULT false;

ALTER TABLE "public"."user_pulley_belief"
  ADD COLUMN "updated_at" timestamp WITH time zone NOT NULL DEFAULT now();

CREATE TYPE "public"."clase_resistencia_reps" AS ENUM (
  'baja',
  'media',
  'alta'
);

CREATE TYPE "public"."clase_varianza_obs" AS ENUM (
  'baja',
  'media',
  'alta'
);

CREATE TYPE "public"."estado_curacion" AS ENUM (
  'curado',
  'parcial',
  'pendiente'
);

CREATE TYPE "public"."grupo_muscular" AS ENUM (
  'pectoral_mayor',
  'deltoide_anterior',
  'deltoide_lateral',
  'deltoide_posterior',
  'dorsal_ancho',
  'trapecio_medio_romboides',
  'trapecio_superior',
  'erectores_espinales',
  'biceps',
  'triceps',
  'antebrazo',
  'cuadriceps',
  'isquiotibiales',
  'aductores',
  'triceps_sural',
  'gluteo_mayor',
  'core_anterior'
);

ALTER TABLE "public"."muscle_group_region"
  ADD COLUMN "grupo" public.grupo_muscular NOT NULL;

CREATE TYPE "public"."modo_polea" AS ENUM (
  'calibracion',
  'unidades_de_pila',
  'traducido'
);

CREATE TYPE "public"."motivo_exclusion" AS ENUM (
  'recepcion_bajo_barra',
  'core_sin_carga',
  'sin_grupo_muscular_metrico',
  'sin_patron_revision_manual'
);

CREATE TYPE "public"."motivo_sustitucion" AS ENUM (
  'equipo_ocupado',
  'equipo_inexistente',
  'molestia_dolor',
  'otro'
);

ALTER TABLE "public"."exercise_set"
  ADD COLUMN "substitution_reason" public.motivo_sustitucion;

ALTER TABLE "public"."exercise_set"
  ADD COLUMN "performed_at" timestamp WITH time zone NOT NULL DEFAULT now();

ALTER TABLE "public"."exercise_set"
  ADD COLUMN "processed_at" timestamp WITH time zone;

ALTER TABLE "public"."exercise_set"
  ADD COLUMN "user_id" uuid NOT NULL;

ALTER TABLE "public"."exercise_set"
  ADD COLUMN "family_id" text NOT NULL;

ALTER TABLE "public"."exercise_set"
  ADD COLUMN "modo_polea" public.modo_polea;

CREATE TYPE "public"."nivel_sustitucion" AS ENUM (
  'misma_familia',
  'mismo_patron',
  'patron_sin_cociente',
  'musculo_afin'
);

ALTER TABLE "public"."exercise_substitute"
  ADD COLUMN "nivel" public.nivel_sustitucion NOT NULL;

ALTER TABLE "public"."exercise_substitute"
  ADD COLUMN "rank" smallint NOT NULL;

ALTER TABLE "public"."exercise_substitute"
  ADD COLUMN "delta_relativo" numeric(6,4);

ALTER TABLE "public"."exercise_substitute"
  ADD COLUMN "sigma_relativo" numeric(6,4) NOT NULL;

CREATE TYPE "public"."patron_movimiento" AS ENUM (
  'empuje_horizontal',
  'empuje_vertical',
  'traccion_horizontal',
  'traccion_vertical',
  'dominante_rodilla',
  'dominante_cadera',
  'transporte',
  'flexion_codo',
  'extension_codo',
  'abduccion_hombro',
  'flexion_hombro',
  'aduccion_horizontal_hombro',
  'abduccion_horizontal_hombro',
  'rotacion_hombro',
  'elevacion_escapular',
  'flexoextension_muneca',
  'extension_rodilla',
  'flexion_rodilla',
  'extension_cadera',
  'aduccion_cadera',
  'abduccion_cadera',
  'flexion_plantar',
  'flexion_tronco',
  'extension_tronco',
  'rotacion_tronco',
  'antiextension'
);

ALTER TABLE "public"."exercise"
  ADD COLUMN "patron" public.patron_movimiento NOT NULL;

ALTER TABLE "public"."exercise"
  ADD COLUMN "family_id" text;

ALTER TABLE "public"."exercise"
  ADD COLUMN "is_compound" boolean NOT NULL;

ALTER TABLE "public"."exercise_family"
  ADD COLUMN "patron" public.patron_movimiento NOT NULL;

ALTER TABLE "public"."exercise_family"
  ADD COLUMN "display_name" text NOT NULL;

ALTER TABLE "public"."exercise_family"
  ADD COLUMN "is_reference" boolean NOT NULL DEFAULT false;

ALTER TABLE "public"."exercise_family"
  ADD COLUMN "delta_log" numeric(6,4);

ALTER TABLE "public"."exercise_family"
  ADD COLUMN "delta_sigma" numeric(6,4) NOT NULL DEFAULT 0.45;

ALTER TABLE "public"."exercise_family"
  ADD COLUMN "ratio_source" text;

ALTER TABLE "public"."exercise_family"
  ADD COLUMN "ratio_quality" public.calidad_cociente NOT NULL DEFAULT 'sin_dato'::public.calidad_cociente;

ALTER TABLE "public"."exercise_family"
  ADD COLUMN "notes" text;

ALTER TABLE "public"."pattern_category"
  ADD COLUMN "patron" public.patron_movimiento NOT NULL;

ALTER TABLE "public"."pattern_category"
  ADD COLUMN "categoria" public.categoria_balance NOT NULL;

CREATE TYPE "public"."region_muscular" AS ENUM (
  'pecho',
  'espalda',
  'hombros',
  'brazos',
  'piernas',
  'gluteos',
  'core'
);

ALTER TABLE "public"."muscle_group_region"
  ADD COLUMN "region" public.region_muscular NOT NULL;

CREATE TYPE "public"."tipo_carga" AS ENUM (
  'barbell',
  'dumbbell',
  'machine_stack',
  'cable',
  'bodyweight'
);

ALTER TABLE "public"."exercise"
  ADD COLUMN "load_type" public.tipo_carga NOT NULL;

CREATE TYPE "public"."verificabilidad_carga" AS ENUM (
  'verificable',
  'semi_verificable',
  'no_verificable'
);

ALTER TABLE "public"."exercise"
  ADD COLUMN "load_verifiability" public.verificabilidad_carga NOT NULL;

ALTER TABLE "public"."exercise"
  ADD COLUMN "min_increment_kg" numeric(5,2) NOT NULL;

ALTER TABLE "public"."exercise"
  ADD COLUMN "bar_weight_kg" numeric(5,2) NOT NULL DEFAULT 0;

ALTER TABLE "public"."exercise"
  ADD COLUMN "load_includes_bar" boolean NOT NULL DEFAULT false;

ALTER TABLE "public"."exercise"
  ADD COLUMN "load_recorded_per_side" boolean NOT NULL DEFAULT false;

ALTER TABLE "public"."exercise"
  ADD COLUMN "is_unilateral" boolean NOT NULL DEFAULT false;

ALTER TABLE "public"."exercise"
  ADD COLUMN "bodyweight_fraction" numeric(4,3) NOT NULL DEFAULT 0;

ALTER TABLE "public"."exercise"
  ADD COLUMN "e1rm_applicable" boolean;

ALTER TABLE "public"."exercise"
  ADD COLUMN "e1rm_valid_max_reps" smallint;

ALTER TABLE "public"."exercise"
  ADD COLUMN "rep_endurance_class" public.clase_resistencia_reps;

ALTER TABLE "public"."exercise"
  ADD COLUMN "observation_variance_class" public.clase_varianza_obs;

ALTER TABLE "public"."exercise"
  ADD COLUMN "systemic_fatigue_cost" numeric(4,3);

ALTER TABLE "public"."exercise"
  ADD COLUMN "allows_failure" boolean;

ALTER TABLE "public"."exercise"
  ADD COLUMN "fractional_volume" jsonb NOT NULL DEFAULT '{}'::jsonb;

ALTER TABLE "public"."exercise"
  ADD COLUMN "estructuras_involucradas" text[] NOT NULL DEFAULT '{}'::text[];

ALTER TABLE "public"."exercise"
  ADD COLUMN "equipment_required" text;

ALTER TABLE "public"."exercise"
  ADD COLUMN "tier" character(2) NOT NULL DEFAULT 'T3'::bpchar;

ALTER TABLE "public"."exercise"
  ADD COLUMN "curation_status" public.estado_curacion NOT NULL DEFAULT 'pendiente'::public.estado_curacion;

ALTER TABLE "public"."exercise"
  ADD COLUMN "is_active" boolean NOT NULL DEFAULT false;

ALTER TABLE "public"."exercise"
  ADD COLUMN "prescribable_v1" boolean NOT NULL DEFAULT false;

ALTER TABLE "public"."exercise"
  ADD COLUMN "pooling_isolated" boolean NOT NULL DEFAULT false;

ALTER TABLE "public"."exercise"
  ADD COLUMN "exclusion_motivo" public.motivo_exclusion;

ALTER TABLE "public"."exercise"
  ADD COLUMN "source_ref" text;

ALTER TABLE "public"."exercise"
  ADD COLUMN "license" text NOT NULL DEFAULT 'public-domain'::text;

ALTER TABLE "public"."exercise"
  ADD COLUMN "created_at" timestamp WITH time zone NOT NULL DEFAULT now();

ALTER TABLE "public"."exercise"
  ADD COLUMN "updated_at" timestamp WITH time zone NOT NULL DEFAULT now();

ALTER TABLE "public"."exercise"
  ADD COLUMN "clase_maquina" public.clase_maquina;

CREATE OR REPLACE FUNCTION public.familias_con_actividad_reciente (
  dias       integer DEFAULT 7,
  min_series integer DEFAULT 5
)
  RETURNS TABLE (
    user_id   uuid,
    family_id text
  )
  LANGUAGE sql
  STABLE
  AS $function$
  SELECT s.user_id, s.family_id
    FROM exercise_set s
   WHERE s.performed_at > now() - (dias || ' days')::interval
     AND s.e1rm_estimate IS NOT NULL
   GROUP BY s.user_id, s.family_id
  HAVING count(*) >= min_series;
$function$;

REVOKE ALL ON FUNCTION "public"."familias_con_actividad_reciente"(integer, integer) FROM PUBLIC, "anon", "authenticated";

CREATE OR REPLACE FUNCTION public.rellenar_denormalizados()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  AS $function$
DECLARE
  v_user_id   UUID;
  v_family_id TEXT;
BEGIN
  SELECT ws.user_id INTO v_user_id
    FROM workout_session ws WHERE ws.id = NEW.session_id;
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'sesion inexistente: %', NEW.session_id
      USING ERRCODE = 'foreign_key_violation';
  END IF;

  SELECT e.family_id INTO v_family_id
    FROM exercise e WHERE e.id = NEW.exercise_id;

  NEW.user_id   := v_user_id;
  NEW.family_id := v_family_id;
  RETURN NEW;
END $function$;

REVOKE ALL ON FUNCTION "public"."rellenar_denormalizados"() FROM PUBLIC, "anon", "authenticated", "service_role";

CREATE OR REPLACE FUNCTION public.rls_auto_enable()
  RETURNS event_trigger
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO 'pg_catalog'
  AS $function$
DECLARE
  cmd record;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg_toast%' AND cmd.schema_name NOT LIKE 'pg_temp%' THEN
      BEGIN
        EXECUTE format('alter table if exists %s enable row level security', cmd.object_identity);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$function$;

REVOKE ALL ON FUNCTION "public"."rls_auto_enable"() FROM PUBLIC, "anon", "authenticated", "service_role";

CREATE OR REPLACE FUNCTION public.user_profile_sellar_declaraciones()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  AS $function$
begin
  if tg_op = 'INSERT' or new.consentimiento_salud_version is distinct from old.consentimiento_salud_version then
    new.consentimiento_salud_en := case when new.consentimiento_salud_version is null then null else now() end;
  else
    new.consentimiento_salud_en := old.consentimiento_salud_en;
  end if;

  if tg_op = 'INSERT' or new.lesion_estado is distinct from old.lesion_estado or new.lesion_zonas is distinct from old.lesion_zonas then
    new.lesion_declarada_en := case when new.lesion_estado is null then null else now() end;
  else
    new.lesion_declarada_en := old.lesion_declarada_en;
  end if;
  return new;
end;
$function$;

REVOKE ALL ON FUNCTION "public"."user_profile_sellar_declaraciones"() FROM "anon", "authenticated", "service_role";

CREATE OR REPLACE FUNCTION public.validate_fractional_volume()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  AS $function$
DECLARE k TEXT; v NUMERIC;
BEGIN
  FOR k, v IN SELECT key, value::TEXT::NUMERIC
              FROM jsonb_each(NEW.fractional_volume) LOOP
    BEGIN
      PERFORM k::grupo_muscular;
    EXCEPTION WHEN invalid_text_representation THEN
      RAISE EXCEPTION 'grupo muscular no reconocido: %', k;
    END;
    IF v <= 0 OR v > 1 THEN
      RAISE EXCEPTION 'coeficiente fuera de rango (0,1] en %: %', k, v;
    END IF;
  END LOOP;
  NEW.updated_at := now();
  RETURN NEW;
END $function$;

REVOKE ALL ON FUNCTION "public"."validate_fractional_volume"() FROM PUBLIC, "anon", "authenticated", "service_role";

ALTER TABLE "public"."exercise"
  ADD CONSTRAINT "ck_active_requires_curation" CHECK (((NOT is_active) OR ((curation_status = 'curado'::public.estado_curacion) AND (family_id IS NOT NULL) AND (name_es_cl IS
    NOT NULL) AND (fractional_volume <> '{}'::jsonb) AND (e1rm_applicable IS NOT NULL) AND (allows_failure IS NOT NULL) AND (rep_endurance_class IS
    NOT NULL) AND (observation_variance_class IS NOT NULL) AND (systemic_fatigue_cost IS NOT NULL))));

ALTER TABLE "public"."exercise"
  ADD CONSTRAINT "ck_bar_weight" CHECK ((((load_type = 'barbell'::public.tipo_carga) = load_includes_bar) AND (load_includes_bar OR (bar_weight_kg = (0)::numeric))));

ALTER TABLE "public"."exercise"
  ADD CONSTRAINT "ck_bw_fraction" CHECK (((bodyweight_fraction >= (0)::numeric) AND (bodyweight_fraction <= (1)::numeric)));

ALTER TABLE "public"."exercise"
  ADD CONSTRAINT "ck_clase_maquina" CHECK (((load_type = 'cable'::public.tipo_carga) = (clase_maquina IS NOT NULL)));

ALTER TABLE "public"."exercise"
  ADD CONSTRAINT "ck_fatigue" CHECK (((systemic_fatigue_cost IS NULL) OR ((systemic_fatigue_cost >= (0)::numeric) AND (systemic_fatigue_cost <= (1)::numeric))));

ALTER TABLE "public"."exercise"
  ADD CONSTRAINT "ck_inactive_requires_reason" CHECK ((is_active OR (exclusion_motivo IS NOT NULL) OR (curation_status <> 'curado'::public.estado_curacion)));

ALTER TABLE "public"."exercise"
  ADD CONSTRAINT "ck_increment" CHECK ((min_increment_kg > (0)::numeric));

ALTER TABLE "public"."exercise"
  ADD CONSTRAINT "ck_per_side" CHECK (((load_type = 'dumbbell'::public.tipo_carga) = load_recorded_per_side));

ALTER TABLE "public"."exercise"
  ADD CONSTRAINT "ck_prescribable_requires_active" CHECK (((NOT prescribable_v1) OR is_active));

ALTER TABLE "public"."exercise_family"
  ADD CONSTRAINT "ck_family_reference" CHECK (((NOT is_reference) OR ((delta_log IS NOT NULL) AND (delta_log = (0)::numeric))));

ALTER TABLE "public"."exercise_family"
  ADD CONSTRAINT "ck_family_sigma" CHECK ((delta_sigma > (0)::numeric));

ALTER TABLE "public"."engine_diagnostics"
  ADD CONSTRAINT "engine_diagnostics_family_id_fkey" FOREIGN KEY (family_id) REFERENCES public.exercise_family(id);

ALTER TABLE "public"."exercise"
  ADD CONSTRAINT "exercise_family_id_fkey" FOREIGN KEY (family_id) REFERENCES public.exercise_family(id);

ALTER TABLE "public"."exercise_set"
  ADD CONSTRAINT "ck_sub_pair" CHECK (((substituted_from IS NULL) = (substitution_reason IS NULL)));

ALTER TABLE "public"."exercise_set"
  ADD CONSTRAINT "exercise_set_exercise_id_fkey" FOREIGN KEY (exercise_id) REFERENCES public.exercise(id);

ALTER TABLE "public"."exercise_set"
  ADD CONSTRAINT "exercise_set_family_id_fkey" FOREIGN KEY (family_id) REFERENCES public.exercise_family(id);

ALTER TABLE "public"."exercise_set"
  ADD CONSTRAINT "exercise_set_substituted_from_fkey" FOREIGN KEY (substituted_from) REFERENCES public.exercise(id);

ALTER TABLE "public"."exercise_substitute"
  ADD CONSTRAINT "ck_sub_rank" CHECK (((rank >= 1) AND (rank <= 3)));

ALTER TABLE "public"."exercise_substitute"
  ADD CONSTRAINT "exercise_substitute_exercise_id_fkey" FOREIGN KEY (exercise_id) REFERENCES public.exercise(id) ON DELETE CASCADE;

ALTER TABLE "public"."exercise_substitute"
  ADD CONSTRAINT "exercise_substitute_substitute_id_fkey" FOREIGN KEY (substitute_id) REFERENCES public.exercise(id) ON DELETE CASCADE;

ALTER TABLE "public"."family_delta_drift"
  ADD CONSTRAINT "family_delta_drift_family_id_fkey" FOREIGN KEY (family_id) REFERENCES public.exercise_family(id);

ALTER TABLE "public"."muscle_group_region"
  ADD CONSTRAINT "muscle_group_region_pkey" PRIMARY KEY (grupo);

ALTER TABLE "public"."pattern_category"
  ADD CONSTRAINT "pattern_category_pkey" PRIMARY KEY (patron);

ALTER TABLE "public"."user_exercise_state"
  ADD CONSTRAINT "user_exercise_state_family_id_fkey" FOREIGN KEY (family_id) REFERENCES public.exercise_family(id);

ALTER TABLE "public"."engine_diagnostics"
  ADD CONSTRAINT "engine_diagnostics_user_id_fkey" FOREIGN KEY (user_id) REFERENCES public.user_profile(user_id) ON DELETE CASCADE;

ALTER TABLE "public"."exercise_set"
  ADD CONSTRAINT "exercise_set_user_id_fkey" FOREIGN KEY (user_id) REFERENCES public.user_profile(user_id) ON DELETE CASCADE;

ALTER TABLE "public"."gym_equipment_profile"
  ADD CONSTRAINT "gym_equipment_profile_user_id_fkey" FOREIGN KEY (user_id) REFERENCES public.user_profile(user_id) ON DELETE CASCADE;

ALTER TABLE "public"."sealed_plan"
  ADD CONSTRAINT "sealed_plan_user_id_fkey" FOREIGN KEY (user_id) REFERENCES public.user_profile(user_id) ON DELETE CASCADE;

ALTER TABLE "public"."session_template"
  ADD CONSTRAINT "session_template_user_id_fkey" FOREIGN KEY (user_id) REFERENCES public.user_profile(user_id) ON DELETE CASCADE;

ALTER TABLE "public"."user_exercise_state"
  ADD CONSTRAINT "user_exercise_state_user_id_fkey" FOREIGN KEY (user_id) REFERENCES public.user_profile(user_id) ON DELETE CASCADE;

ALTER TABLE "public"."user_profile"
  ADD CONSTRAINT "user_profile_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."user_pulley_belief"
  ADD CONSTRAINT "ck_belief_dim" CHECK ((array_length(probabilidad, 1) = 4));

ALTER TABLE "public"."user_pulley_belief"
  ADD CONSTRAINT "ck_belief_modal" CHECK (((modal IS NULL) OR ((modal >= 1) AND (modal <= 4))));

ALTER TABLE "public"."user_pulley_belief"
  ADD CONSTRAINT "ck_belief_suma"
    CHECK (((array_position(probabilidad, NULL::numeric) IS NULL) AND (abs(((((probabilidad[1] + probabilidad[2]) + probabilidad[3]) + probabilidad[4]) - (1)::numeric)) < 0.001)));

ALTER TABLE "public"."user_pulley_belief"
  ADD CONSTRAINT "user_pulley_belief_gym_id_fkey" FOREIGN KEY (gym_id) REFERENCES public.gym_equipment_profile(id) ON DELETE CASCADE;

ALTER TABLE "public"."user_pulley_belief"
  ADD CONSTRAINT "user_pulley_belief_pkey" PRIMARY KEY (user_id, gym_id, clase);

ALTER TABLE "public"."user_pulley_belief"
  ADD CONSTRAINT "user_pulley_belief_user_id_fkey" FOREIGN KEY (user_id) REFERENCES public.user_profile(user_id) ON DELETE CASCADE;

ALTER TABLE "public"."user_rir_bias"
  ADD CONSTRAINT "user_rir_bias_user_id_fkey" FOREIGN KEY (user_id) REFERENCES public.user_profile(user_id) ON DELETE CASCADE;

ALTER TABLE "public"."workout_session"
  ADD CONSTRAINT "workout_session_gym_id_fkey" FOREIGN KEY (gym_id) REFERENCES public.gym_equipment_profile(id);

ALTER TABLE "public"."exercise_set"
  ADD CONSTRAINT "exercise_set_session_id_fkey" FOREIGN KEY (session_id) REFERENCES public.workout_session(id) ON DELETE CASCADE;

ALTER TABLE "public"."workout_session"
  ADD CONSTRAINT "workout_session_user_id_fkey" FOREIGN KEY (user_id) REFERENCES public.user_profile(user_id) ON DELETE CASCADE;

CREATE VIEW "public"."v_cobertura_patrones" AS  SELECT f.patron,
    count(DISTINCT e.id) AS ejercicios,
    count(DISTINCT f.id) AS familias,
    count(DISTINCT f.id) FILTER (WHERE f.is_reference) AS con_referencia,
    count(DISTINCT f.id) FILTER (WHERE (f.delta_log IS NOT NULL)) AS con_cociente,
    count(DISTINCT f.id) FILTER (WHERE (( SELECT count(*) AS count
           FROM public.exercise e2
          WHERE ((e2.family_id = f.id) AND e2.is_active)) = 1)) AS familias_de_un_solo_ejercicio,
        CASE
            WHEN (count(DISTINCT f.id) FILTER (WHERE (f.delta_log IS NOT NULL)) = 0) THEN 'sin_transferencia'::text
            WHEN (count(DISTINCT e.id) < 2) THEN 'sin_sustituto'::text
            ELSE 'ok'::text
        END AS estado
   FROM (public.exercise e
     JOIN public.exercise_family f ON ((f.id = e.family_id)))
  WHERE e.is_active
  GROUP BY f.patron
  ORDER BY (count(DISTINCT f.id) FILTER (WHERE (f.delta_log IS NOT NULL))), (count(DISTINCT e.id));

REVOKE ALL ON TABLE "public"."v_cobertura_patrones" FROM "anon", "authenticated";

CREATE VIEW "public"."v_diagnostico_ultimo" WITH (security_invoker=true) AS  SELECT DISTINCT ON (d.user_id, d.family_id) d.user_id,
    d.family_id,
    f.patron,
    d.veredicto,
    d.nis_medio,
    d.innovacion_media,
    d.factor_conforme,
    d.fuerza_kg,
    d.computed_at
   FROM (public.engine_diagnostics d
     JOIN public.exercise_family f ON ((f.id = d.family_id)))
  ORDER BY d.user_id, d.family_id, d.computed_at DESC;

CREATE VIEW "public"."v_diagnostico_alertas" AS  SELECT user_id,
    family_id,
    patron,
    veredicto,
    nis_medio,
    innovacion_media,
    computed_at
   FROM public.v_diagnostico_ultimo
  WHERE (veredicto = ANY (ARRAY['sesgo_sistematico'::text, 'ruido_subestimado'::text]))
  ORDER BY computed_at DESC;

REVOKE ALL ON TABLE "public"."v_diagnostico_alertas" FROM "anon", "authenticated";

CREATE VIEW "public"."v_diagnostico_resumen_familia" AS  SELECT family_id,
    patron,
    count(*) AS usuarios,
    count(*) FILTER (WHERE (veredicto = 'calibrado'::text)) AS calibrados,
    count(*) FILTER (WHERE (veredicto = 'sesgo_sistematico'::text)) AS con_sesgo,
    count(*) FILTER (WHERE (veredicto = 'ruido_subestimado'::text)) AS ruido_subestimado,
    count(*) FILTER (WHERE (veredicto = 'ruido_sobrestimado'::text)) AS ruido_sobrestimado,
    count(*) FILTER (WHERE (veredicto = 'datos_insuficientes'::text)) AS datos_insuficientes,
    round(((count(*) FILTER (WHERE (veredicto = 'sesgo_sistematico'::text)))::numeric / (NULLIF(count(*) FILTER (WHERE (veredicto <> 'datos_insuficientes'::text)), 0))::numeric), 3) AS proporcion_con_sesgo
   FROM public.v_diagnostico_ultimo
  GROUP BY family_id, patron
  ORDER BY (round(((count(*) FILTER (WHERE (veredicto = 'sesgo_sistematico'::text)))::numeric / (NULLIF(count(*) FILTER (WHERE (veredicto <> 'datos_insuficientes'::text)), 0))::numeric), 3)) DESC NULLS LAST, (count(*)) DESC;

REVOKE ALL ON TABLE "public"."v_diagnostico_resumen_familia" FROM "anon", "authenticated";

REVOKE ALL ON TABLE "public"."v_diagnostico_ultimo" FROM "anon";

CREATE VIEW "public"."v_reproceso_salud" AS  SELECT j.jobid,
    r.runid,
    r.status AS estado_cron,
    r.start_time,
    r.end_time,
    (r.end_time - r.start_time) AS duracion,
    ( SELECT count(*) AS count
           FROM public.engine_diagnostics d
          WHERE ((d.computed_at >= r.start_time) AND (d.computed_at <= (r.end_time + '00:05:00'::interval)))) AS diagnosticos_escritos
   FROM (cron.job j
     JOIN cron.job_run_details r ON ((r.jobid = j.jobid)))
  WHERE (j.jobname = 'reproceso-nocturno'::text)
  ORDER BY r.start_time DESC
 LIMIT 30;

REVOKE ALL ON TABLE "public"."v_reproceso_salud" FROM "anon", "authenticated";

CREATE VIEW "public"."v_session_balance" WITH (security_invoker=on) AS  SELECT s.session_id,
    pc.categoria,
    count(*) AS series
   FROM ((public.exercise_set s
     JOIN public.exercise e ON ((e.id = s.exercise_id)))
     JOIN public.pattern_category pc ON ((pc.patron = e.patron)))
  GROUP BY s.session_id, pc.categoria;

REVOKE ALL ON TABLE "public"."v_session_balance" FROM "anon";

CREATE VIEW "public"."v_set_region_volume" WITH (security_invoker=on) AS  SELECT s.id AS set_id,
    s.session_id,
    r.region,
    max(((v.value)::text)::numeric) AS volumen
   FROM (((public.exercise_set s
     JOIN public.exercise e ON ((e.id = s.exercise_id)))
     CROSS JOIN LATERAL jsonb_each(e.fractional_volume) v(key, value))
     JOIN public.muscle_group_region r ON ((r.grupo = (v.key)::public.grupo_muscular)))
  GROUP BY s.id, s.session_id, r.region;

REVOKE ALL ON TABLE "public"."v_set_region_volume" FROM "anon";

CREATE INDEX ix_diag_alerta ON public.engine_diagnostics USING btree (computed_at DESC)
  WHERE (veredicto = ANY (ARRAY['sesgo_sistematico'::text, 'ruido_subestimado'::text]));

CREATE INDEX ix_exercise_active ON public.exercise USING btree (is_active)
  WHERE is_active;

CREATE INDEX ix_exercise_aliases ON public.exercise USING gin (voice_aliases);

CREATE INDEX ix_exercise_family ON public.exercise USING btree (family_id);

CREATE INDEX ix_exercise_patron ON public.exercise USING btree (patron);

CREATE INDEX ix_exercise_volume ON public.exercise USING gin (fractional_volume);

CREATE INDEX ix_plan_active ON public.sealed_plan USING btree (user_id, valid_until DESC);

CREATE INDEX ix_set_pending ON public.exercise_set USING btree (processed_at)
  WHERE (processed_at IS NULL);

CREATE INDEX ix_set_session ON public.exercise_set USING btree (session_id);

CREATE INDEX ix_set_user_family ON public.exercise_set USING btree (user_id, family_id, performed_at DESC);

CREATE INDEX ix_set_user_time ON public.exercise_set USING btree (exercise_id, performed_at DESC);

CREATE INDEX ix_template_user ON public.session_template USING btree (user_id, orden)
  WHERE is_active;

CREATE UNIQUE INDEX uq_gym_principal_por_usuario ON public.gym_equipment_profile USING btree (user_id)
  WHERE is_default;

CREATE UNIQUE INDEX ux_family_reference_per_pattern ON public.exercise_family USING btree (patron)
  WHERE is_reference;

CREATE UNIQUE INDEX ux_gym_default ON public.gym_equipment_profile USING btree (user_id)
  WHERE is_default;

CREATE UNIQUE INDEX ux_substitute_rank ON public.exercise_substitute USING btree (exercise_id, rank);

CREATE TRIGGER tg_exercise_validate
  BEFORE INSERT OR UPDATE ON public.exercise
  FOR EACH ROW
  EXECUTE FUNCTION public.validate_fractional_volume();

CREATE TRIGGER tg_set_denormalizar
  BEFORE INSERT OR UPDATE ON public.exercise_set
  FOR EACH ROW
  EXECUTE FUNCTION public.rellenar_denormalizados();

CREATE TRIGGER trg_user_profile_sellar_declaraciones
  BEFORE INSERT OR UPDATE ON public.user_profile
  FOR EACH ROW
  EXECUTE FUNCTION public.user_profile_sellar_declaraciones();

CREATE POLICY "diag_lectura" ON "public"."engine_diagnostics"
  FOR SELECT
  TO "authenticated"
  USING ((user_id = auth.uid()));

CREATE POLICY "catalogo_lectura" ON "public"."exercise"
  FOR SELECT
  TO "authenticated"
  USING (true);

CREATE POLICY "familias_lectura" ON "public"."exercise_family"
  FOR SELECT
  TO "authenticated"
  USING (true);

CREATE POLICY "series_borrado" ON "public"."exercise_set"
  FOR DELETE
  TO "authenticated"
  USING ((user_id = auth.uid()));

CREATE POLICY "series_insercion" ON "public"."exercise_set"
  FOR INSERT
  TO "authenticated"
  WITH CHECK (((user_id = auth.uid()) AND (EXISTS ( SELECT 1
   FROM public.workout_session ws
  WHERE ((ws.id = exercise_set.session_id) AND (ws.user_id = auth.uid()))))));

CREATE POLICY "series_lectura" ON "public"."exercise_set"
  FOR SELECT
  TO "authenticated"
  USING ((user_id = auth.uid()));

CREATE POLICY "series_modificacion" ON "public"."exercise_set"
  FOR UPDATE
  TO "authenticated"
  USING ((user_id = auth.uid()))
  WITH CHECK ((user_id = auth.uid()));

CREATE POLICY "sustitutos_lectura" ON "public"."exercise_substitute"
  FOR SELECT
  TO "authenticated"
  USING (true);

CREATE POLICY "gimnasio_propio" ON "public"."gym_equipment_profile"
  FOR ALL
  TO "authenticated"
  USING ((user_id = auth.uid()))
  WITH CHECK ((user_id = auth.uid()));

CREATE POLICY "etiquetas_lectura" ON "public"."i18n_label"
  FOR SELECT
  TO "anon", "authenticated"
  USING (true);

CREATE POLICY "regiones_lectura" ON "public"."muscle_group_region"
  FOR SELECT
  TO "authenticated"
  USING (true);

CREATE POLICY "patrones_lectura" ON "public"."pattern_category"
  FOR SELECT
  TO "authenticated"
  USING (true);

CREATE POLICY "plan_lectura" ON "public"."sealed_plan"
  FOR SELECT
  TO "authenticated"
  USING ((user_id = auth.uid()));

CREATE POLICY "plantilla_propia" ON "public"."session_template"
  FOR ALL
  TO "authenticated"
  USING ((user_id = auth.uid()))
  WITH CHECK ((user_id = auth.uid()));

CREATE POLICY "estado_lectura" ON "public"."user_exercise_state"
  FOR SELECT
  TO "authenticated"
  USING ((user_id = auth.uid()));

CREATE POLICY "perfil_propio" ON "public"."user_profile"
  FOR ALL
  TO "authenticated"
  USING ((user_id = auth.uid()))
  WITH CHECK ((user_id = auth.uid()));

CREATE POLICY "creencia_lectura" ON "public"."user_pulley_belief"
  FOR SELECT
  TO "authenticated"
  USING ((user_id = auth.uid()));

CREATE POLICY "sesgo_lectura" ON "public"."user_rir_bias"
  FOR SELECT
  TO "authenticated"
  USING ((user_id = auth.uid()));

CREATE POLICY "sesion_propia" ON "public"."workout_session"
  FOR ALL
  TO "authenticated"
  USING ((user_id = auth.uid()))
  WITH CHECK (((user_id = auth.uid()) AND ((gym_id IS NULL) OR (EXISTS ( SELECT 1
   FROM public.gym_equipment_profile g
  WHERE ((g.id = workout_session.gym_id) AND (g.user_id = auth.uid())))))));

CREATE EVENT TRIGGER "ensure_rls"
  ON ddl_command_end
  WHEN TAG IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
  EXECUTE FUNCTION "public"."rls_auto_enable"();

COMMENT ON COLUMN "public"."exercise"."is_active" IS 'Curado y en servicio. NO significa Â«supero el filtro de exclusionÂ»: eso lo dice exclusion_motivo IS NULL.';

COMMENT ON COLUMN "public"."exercise"."pooling_isolated" IS 'Valor por defecto. El motor lo levanta si la relacion de poleas resulta concluyente para el par (usuario, maquina).';

COMMENT ON EXTENSION "pg_cron" IS 'Job scheduler for PostgreSQL';

COMMENT ON EXTENSION "pg_net" IS 'Async HTTP';

COMMENT ON FUNCTION "public"."rellenar_denormalizados"() IS 'Deriva user_id y family_id SIEMPRE. Un valor enviado por el cliente se descarta.';

COMMENT ON TABLE "public"."family_delta_drift" IS 'Sin politica deliberadamente: sÃ³lo accesible por el rol de servicio.';

COMMENT ON VIEW "public"."v_cobertura_patrones" IS 'Diagnóstico de patrones de movimiento subrepresentados (D3). Admin, no Data API.';

COMMENT ON VIEW "public"."v_diagnostico_alertas" IS 'Últimos diagnósticos con veredicto de alerta (sesgo_sistematico o ruido_subestimado). Admin, no Data API.';

COMMENT ON VIEW "public"."v_diagnostico_resumen_familia" IS 'Distribución de veredictos por familia, sobre el último diagnóstico de cada usuario. Admin, no Data API.';

COMMENT ON VIEW "public"."v_diagnostico_ultimo" IS 'Última fila de engine_diagnostics por (usuario, familia). Admin, no Data API.';

COMMENT ON VIEW "public"."v_reproceso_salud" IS 'Últimas 30 ejecuciones del cron nocturno, cruzadas con cuántos diagnósticos escribieron. Admin, no Data API.';

REVOKE ALL ON FUNCTION "public"."familias_con_actividad_reciente"(integer, integer) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."familias_con_actividad_reciente"(integer, integer) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."familias_con_actividad_reciente"(integer, integer) TO "service_role";

REVOKE ALL ON FUNCTION "public"."rellenar_denormalizados"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."rellenar_denormalizados"() TO "postgres";

REVOKE ALL ON FUNCTION "public"."rls_auto_enable"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."rls_auto_enable"() TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."user_profile_sellar_declaraciones"() TO PUBLIC;

REVOKE ALL ON FUNCTION "public"."user_profile_sellar_declaraciones"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."user_profile_sellar_declaraciones"() TO "postgres";

REVOKE ALL ON FUNCTION "public"."validate_fractional_volume"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."validate_fractional_volume"() TO "postgres";

REVOKE ALL ON TABLE "public"."engine_diagnostics" FROM "authenticated";

GRANT SELECT ON TABLE "public"."engine_diagnostics" TO "authenticated";

REVOKE ALL ON TABLE "public"."engine_diagnostics" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."engine_diagnostics" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."engine_diagnostics" TO "service_role";

REVOKE ALL ON TABLE "public"."exercise" FROM "authenticated";

GRANT SELECT ON TABLE "public"."exercise" TO "authenticated";

REVOKE ALL ON TABLE "public"."exercise" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."exercise" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."exercise" TO "service_role";

REVOKE ALL ON TABLE "public"."exercise_family" FROM "authenticated";

GRANT SELECT ON TABLE "public"."exercise_family" TO "authenticated";

REVOKE ALL ON TABLE "public"."exercise_family" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."exercise_family" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."exercise_family" TO "service_role";

REVOKE ALL ON TABLE "public"."exercise_set" FROM "authenticated";

REVOKE ALL ("exercise_id") ON TABLE "public"."exercise_set" FROM "authenticated";

GRANT INSERT ("exercise_id") ON TABLE "public"."exercise_set" TO "authenticated";

REVOKE ALL ("family_id") ON TABLE "public"."exercise_set" FROM "authenticated";

GRANT INSERT ("family_id") ON TABLE "public"."exercise_set" TO "authenticated";

REVOKE ALL ("id") ON TABLE "public"."exercise_set" FROM "authenticated";

GRANT INSERT ("id") ON TABLE "public"."exercise_set" TO "authenticated";

REVOKE ALL ("input_method") ON TABLE "public"."exercise_set" FROM "authenticated";

GRANT INSERT ("input_method"), UPDATE ("input_method") ON TABLE "public"."exercise_set" TO "authenticated";

REVOKE ALL ("performed_at") ON TABLE "public"."exercise_set" FROM "authenticated";

GRANT INSERT ("performed_at") ON TABLE "public"."exercise_set" TO "authenticated";

REVOKE ALL ("reps") ON TABLE "public"."exercise_set" FROM "authenticated";

GRANT INSERT ("reps"), UPDATE ("reps") ON TABLE "public"."exercise_set" TO "authenticated";

REVOKE ALL ("rir_reported") ON TABLE "public"."exercise_set" FROM "authenticated";

GRANT INSERT ("rir_reported"), UPDATE ("rir_reported") ON TABLE "public"."exercise_set" TO "authenticated";

REVOKE ALL ("session_id") ON TABLE "public"."exercise_set" FROM "authenticated";

GRANT INSERT ("session_id") ON TABLE "public"."exercise_set" TO "authenticated";

REVOKE ALL ("set_index") ON TABLE "public"."exercise_set" FROM "authenticated";

GRANT INSERT ("set_index") ON TABLE "public"."exercise_set" TO "authenticated";

REVOKE ALL ("side") ON TABLE "public"."exercise_set" FROM "authenticated";

GRANT INSERT ("side"), UPDATE ("side") ON TABLE "public"."exercise_set" TO "authenticated";

REVOKE ALL ("substituted_from") ON TABLE "public"."exercise_set" FROM "authenticated";

GRANT INSERT ("substituted_from"), UPDATE ("substituted_from") ON TABLE "public"."exercise_set" TO "authenticated";

REVOKE ALL ("substitution_reason") ON TABLE "public"."exercise_set" FROM "authenticated";

GRANT INSERT ("substitution_reason"), UPDATE ("substitution_reason") ON TABLE "public"."exercise_set" TO "authenticated";

REVOKE ALL ("user_id") ON TABLE "public"."exercise_set" FROM "authenticated";

GRANT INSERT ("user_id") ON TABLE "public"."exercise_set" TO "authenticated";

REVOKE ALL ("voice_confidence") ON TABLE "public"."exercise_set" FROM "authenticated";

GRANT INSERT ("voice_confidence"), UPDATE ("voice_confidence") ON TABLE "public"."exercise_set" TO "authenticated";

REVOKE ALL ("weight_input") ON TABLE "public"."exercise_set" FROM "authenticated";

GRANT INSERT ("weight_input"), UPDATE ("weight_input") ON TABLE "public"."exercise_set" TO "authenticated";

GRANT DELETE, SELECT ON TABLE "public"."exercise_set" TO "authenticated";

REVOKE ALL ON TABLE "public"."exercise_set" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."exercise_set" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."exercise_set" TO "service_role";

REVOKE ALL ON TABLE "public"."exercise_substitute" FROM "authenticated";

GRANT SELECT ON TABLE "public"."exercise_substitute" TO "authenticated";

REVOKE ALL ON TABLE "public"."exercise_substitute" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."exercise_substitute" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."exercise_substitute" TO "service_role";

REVOKE ALL ON TABLE "public"."family_delta_drift" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."family_delta_drift" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."family_delta_drift" TO "service_role";

REVOKE ALL ON TABLE "public"."gym_equipment_profile" FROM "authenticated";

GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE "public"."gym_equipment_profile" TO "authenticated";

REVOKE ALL ON TABLE "public"."gym_equipment_profile" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."gym_equipment_profile" TO "postgres";

REVOKE ALL ON TABLE "public"."gym_equipment_profile" FROM "service_role";

GRANT MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE ON TABLE "public"."gym_equipment_profile" TO "service_role";

REVOKE ALL ON TABLE "public"."i18n_label" FROM "anon";

GRANT SELECT ON TABLE "public"."i18n_label" TO "anon";

REVOKE ALL ON TABLE "public"."i18n_label" FROM "authenticated";

GRANT SELECT ON TABLE "public"."i18n_label" TO "authenticated";

REVOKE ALL ON TABLE "public"."i18n_label" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."i18n_label" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."i18n_label" TO "service_role";

REVOKE ALL ON TABLE "public"."muscle_group_region" FROM "authenticated";

GRANT SELECT ON TABLE "public"."muscle_group_region" TO "authenticated";

REVOKE ALL ON TABLE "public"."muscle_group_region" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."muscle_group_region" TO "postgres";

REVOKE ALL ON TABLE "public"."muscle_group_region" FROM "service_role";

GRANT MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE ON TABLE "public"."muscle_group_region" TO "service_role";

REVOKE ALL ON TABLE "public"."pattern_category" FROM "authenticated";

GRANT SELECT ON TABLE "public"."pattern_category" TO "authenticated";

REVOKE ALL ON TABLE "public"."pattern_category" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."pattern_category" TO "postgres";

REVOKE ALL ON TABLE "public"."pattern_category" FROM "service_role";

GRANT MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE ON TABLE "public"."pattern_category" TO "service_role";

REVOKE ALL ON TABLE "public"."sealed_plan" FROM "authenticated";

GRANT SELECT ON TABLE "public"."sealed_plan" TO "authenticated";

REVOKE ALL ON TABLE "public"."sealed_plan" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."sealed_plan" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."sealed_plan" TO "service_role";

REVOKE ALL ON TABLE "public"."session_template" FROM "authenticated";

GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE "public"."session_template" TO "authenticated";

REVOKE ALL ON TABLE "public"."session_template" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."session_template" TO "postgres";

REVOKE ALL ON TABLE "public"."session_template" FROM "service_role";

GRANT MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE ON TABLE "public"."session_template" TO "service_role";

REVOKE ALL ON TABLE "public"."user_exercise_state" FROM "authenticated";

GRANT SELECT ON TABLE "public"."user_exercise_state" TO "authenticated";

REVOKE ALL ON TABLE "public"."user_exercise_state" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."user_exercise_state" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."user_exercise_state" TO "service_role";

REVOKE ALL ON TABLE "public"."user_profile" FROM "authenticated";

REVOKE ALL ("consentimiento_salud_en") ON TABLE "public"."user_profile" FROM "authenticated";

GRANT SELECT ("consentimiento_salud_en") ON TABLE "public"."user_profile" TO "authenticated";

REVOKE ALL ("consentimiento_salud_version") ON TABLE "public"."user_profile" FROM "authenticated";

GRANT INSERT ("consentimiento_salud_version"), SELECT ("consentimiento_salud_version"), UPDATE ("consentimiento_salud_version") ON TABLE "public"."user_profile" TO "authenticated";

REVOKE ALL ("estatura_cm") ON TABLE "public"."user_profile" FROM "authenticated";

GRANT INSERT ("estatura_cm"), SELECT ("estatura_cm"), UPDATE ("estatura_cm") ON TABLE "public"."user_profile" TO "authenticated";

REVOKE ALL ("lesion_declarada_en") ON TABLE "public"."user_profile" FROM "authenticated";

GRANT SELECT ("lesion_declarada_en") ON TABLE "public"."user_profile" TO "authenticated";

REVOKE ALL ("lesion_estado") ON TABLE "public"."user_profile" FROM "authenticated";

GRANT INSERT ("lesion_estado"), SELECT ("lesion_estado"), UPDATE ("lesion_estado") ON TABLE "public"."user_profile" TO "authenticated";

REVOKE ALL ("lesion_zonas") ON TABLE "public"."user_profile" FROM "authenticated";

GRANT INSERT ("lesion_zonas"), SELECT ("lesion_zonas"), UPDATE ("lesion_zonas") ON TABLE "public"."user_profile" TO "authenticated";

REVOKE ALL ("nombre") ON TABLE "public"."user_profile" FROM "authenticated";

GRANT INSERT ("nombre"), SELECT ("nombre"), UPDATE ("nombre") ON TABLE "public"."user_profile" TO "authenticated";

GRANT INSERT, SELECT, UPDATE ON TABLE "public"."user_profile" TO "authenticated";

REVOKE ALL ON TABLE "public"."user_profile" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."user_profile" TO "postgres";

REVOKE ALL ON TABLE "public"."user_profile" FROM "service_role";

GRANT MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE ON TABLE "public"."user_profile" TO "service_role";

REVOKE ALL ON TABLE "public"."user_pulley_belief" FROM "authenticated";

GRANT SELECT ON TABLE "public"."user_pulley_belief" TO "authenticated";

REVOKE ALL ON TABLE "public"."user_pulley_belief" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."user_pulley_belief" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."user_pulley_belief" TO "service_role";

REVOKE ALL ON TABLE "public"."user_rir_bias" FROM "authenticated";

GRANT SELECT ON TABLE "public"."user_rir_bias" TO "authenticated";

REVOKE ALL ON TABLE "public"."user_rir_bias" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."user_rir_bias" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."user_rir_bias" TO "service_role";

REVOKE ALL ON TABLE "public"."workout_session" FROM "authenticated";

GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE "public"."workout_session" TO "authenticated";

REVOKE ALL ON TABLE "public"."workout_session" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."workout_session" TO "postgres";

REVOKE ALL ON TABLE "public"."workout_session" FROM "service_role";

GRANT MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE ON TABLE "public"."workout_session" TO "service_role";

REVOKE ALL ON TABLE "public"."v_cobertura_patrones" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."v_cobertura_patrones" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."v_cobertura_patrones" TO "service_role";

REVOKE ALL ON TABLE "public"."v_diagnostico_alertas" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."v_diagnostico_alertas" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."v_diagnostico_alertas" TO "service_role";

REVOKE ALL ON TABLE "public"."v_diagnostico_resumen_familia" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."v_diagnostico_resumen_familia" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."v_diagnostico_resumen_familia" TO "service_role";

REVOKE ALL ON TABLE "public"."v_diagnostico_ultimo" FROM "authenticated";

GRANT SELECT ON TABLE "public"."v_diagnostico_ultimo" TO "authenticated";

REVOKE ALL ON TABLE "public"."v_diagnostico_ultimo" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."v_diagnostico_ultimo" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."v_diagnostico_ultimo" TO "service_role";

REVOKE ALL ON TABLE "public"."v_reproceso_salud" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."v_reproceso_salud" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."v_reproceso_salud" TO "service_role";

REVOKE ALL ON TABLE "public"."v_session_balance" FROM "authenticated";

GRANT SELECT ON TABLE "public"."v_session_balance" TO "authenticated";

REVOKE ALL ON TABLE "public"."v_session_balance" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."v_session_balance" TO "postgres";

REVOKE ALL ON TABLE "public"."v_session_balance" FROM "service_role";

GRANT MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE ON TABLE "public"."v_session_balance" TO "service_role";

REVOKE ALL ON TABLE "public"."v_set_region_volume" FROM "authenticated";

GRANT SELECT ON TABLE "public"."v_set_region_volume" TO "authenticated";

REVOKE ALL ON TABLE "public"."v_set_region_volume" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."v_set_region_volume" TO "postgres";

REVOKE ALL ON TABLE "public"."v_set_region_volume" FROM "service_role";

GRANT MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE ON TABLE "public"."v_set_region_volume" TO "service_role";

ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT SELECT, USAGE ON SEQUENCES TO "service_role";

SELECT cron.schedule_in_database('reproceso-nocturno', '0 8 * * *', '
  select net.http_post(
    url := (select decrypted_secret from vault.decrypted_secrets where name = ''project_url'') || ''/functions/v1/engine/reprocess'',
    headers := jsonb_build_object(
      ''Content-Type'', ''application/json'',
      ''Authorization'', ''Bearer '' || (select decrypted_secret from vault.decrypted_secrets where name = ''anon_key''),
      ''x-cron-secret'', (select decrypted_secret from vault.decrypted_secrets where name = ''cron_secret'')
    ),
    body := ''{}''::jsonb
  ) as request_id;
  ', 'postgres', NULL, true);

