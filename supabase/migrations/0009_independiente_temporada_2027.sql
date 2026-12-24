-- ============================================================================
-- 0009 · Club Independiente de JL + temporada Primera 2027 (inicio marzo/abril)
--
-- Ingresa el nuevo club afiliado y sobreescribe la temporada en curso:
--   · Temporada 2026 pasa a estado 'finalizado'
--   · Nueva temporada 2027, torneo 'Primera División 2027', estado 'proximo'
--   · Fixture completo: 5 clubes, ida y vuelta, 10 fechas, sábados 19:00/21:00
--   · Sedes y fechas exactas [a confirmar con la liga] — ajustables desde /admin/fixture
--
-- Convención (Docs/02 §6): 0001 no se toca; los cambios van en migraciones nuevas.
-- ============================================================================

do $$
declare
  v_org        uuid := 'a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11';
  v_id_ind     uuid := '00000000-0000-0000-0000-0000000001c6';
  v_cat_primer uuid;
  v_torneo_2027 uuid;
  v_eq_ind     uuid;
  v_eq_plaza   uuid;
  v_eq_rowin   uuid;
  v_eq_estud   uuid;
  v_eq_juv     uuid;
begin
  -- ------------------------------------------------------------ 1. club -----
  insert into clubes (id, org_id, nombre, slug, escudo_url, color1, color2, gimnasio, activo)
  values (
    v_id_ind, v_org, 'Independiente de JL', 'independiente-jl',
    '/escudos/independiente-jl-rbg-logo.webp',
    '#ffffff', '#000000',
    'Gimnasio de Independiente de JL [a confirmar con la liga]',
    true
  )
  on conflict (org_id, slug) do nothing;

  -- --------------------------------------------------------- 2. categoría --
  select id into v_cat_primer from categorias
  where org_id = v_org and nombre = 'Primera';

  if v_cat_primer is null then
    raise exception 'Categoria Primera no existe para org %', v_org;
  end if;

  -- ---------------------------------------------------------- 3. equipo -----
  insert into equipos (org_id, club_id, categoria_id, nombre_mostrar, activo)
  values (v_org, v_id_ind, v_cat_primer, 'Independiente de JL - 1RA', true);

  select id into v_eq_ind from equipos
  where org_id = v_org and club_id = v_id_ind and categoria_id = v_cat_primer;

  -- IDs de los equipos de Primera existentes (para armar el fixture)
  select eq.id into v_eq_plaza from equipos eq join clubes c on c.id = eq.club_id
    where eq.org_id = v_org and c.slug = 'plaza-colonia' and eq.categoria_id = v_cat_primer;
  select eq.id into v_eq_rowin from equipos eq join clubes c on c.id = eq.club_id
    where eq.org_id = v_org and c.slug = 'colonia-rowing' and eq.categoria_id = v_cat_primer;
  select eq.id into v_eq_estud from equipos eq join clubes c on c.id = eq.club_id
    where eq.org_id = v_org and c.slug = 'estudiantes-el-colla' and eq.categoria_id = v_cat_primer;
  select eq.id into v_eq_juv from equipos eq join clubes c on c.id = eq.club_id
    where eq.org_id = v_org and c.slug = 'juventud-caj' and eq.categoria_id = v_cat_primer;

  -- --------------------------------------------------------- 4. temporada --
  -- Temporada 2026 pasa a finalizada (sobrescrita por la 2027)
  update torneos set estado = 'finalizado'
  where org_id = v_org and temporada = 2026 and estado <> 'finalizado';

  -- Nueva temporada 2027: inicio abril (próximo a marzo/abril solicitado)
  insert into torneos (org_id, categoria_id, temporada, nombre, formato, estado, estadisticas_detalladas)
  values (v_org, v_cat_primer, 2027, 'Primera División 2027', 'liga', 'proximo', true)
  returning id into v_torneo_2027;

  -- --------------------------------------------------------- 5. fixture -----
  -- 5 clubes, ida y vuelta, 10 fechas, cada par se enfrenta 2 veces (una local cada uno).
  -- Cada club descansa 2 veces (una en ida, una en vuelta).
  -- Sedes y fechas exactas [a confirmar con la liga].
  insert into partidos (org_id, torneo_id, ronda, fecha_hora, sede, equipo_local_id, equipo_visitante_id, estado, nota_publica)
  values
    -- Fecha 1 · sábado 03/04/2027 · Independiente descansa
    (v_org, v_torneo_2027, '1', make_timestamptz(2027, 4, 3, 19, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_plaza, v_eq_rowin, 'programado', null),
    (v_org, v_torneo_2027, '1', make_timestamptz(2027, 4, 3, 21, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_estud, v_eq_juv, 'programado', null),

    -- Fecha 2 · sábado 10/04/2027 · Juventud descansa
    (v_org, v_torneo_2027, '2', make_timestamptz(2027, 4, 10, 19, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_plaza, v_eq_estud, 'programado', null),
    (v_org, v_torneo_2027, '2', make_timestamptz(2027, 4, 10, 21, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_rowin, v_eq_ind, 'programado', null),

    -- Fecha 3 · sábado 17/04/2027 · Rowing descansa
    (v_org, v_torneo_2027, '3', make_timestamptz(2027, 4, 17, 19, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_plaza, v_eq_juv, 'programado', null),
    (v_org, v_torneo_2027, '3', make_timestamptz(2027, 4, 17, 21, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_estud, v_eq_ind, 'programado', null),

    -- Fecha 4 · sábado 24/04/2027 · Estudiantes descansa
    (v_org, v_torneo_2027, '4', make_timestamptz(2027, 4, 24, 19, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_plaza, v_eq_ind, 'programado', null),
    (v_org, v_torneo_2027, '4', make_timestamptz(2027, 4, 24, 21, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_rowin, v_eq_juv, 'programado', null),

    -- Fecha 5 · sábado 01/05/2027 · Plaza descansa
    (v_org, v_torneo_2027, '5', make_timestamptz(2027, 5, 1, 19, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_rowin, v_eq_estud, 'programado', null),
    (v_org, v_torneo_2027, '5', make_timestamptz(2027, 5, 1, 21, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_juv, v_eq_ind, 'programado', null),

    -- Fecha 6 · sábado 08/05/2027 · Independiente descansa (vuelta)
    (v_org, v_torneo_2027, '6', make_timestamptz(2027, 5, 8, 19, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_rowin, v_eq_plaza, 'programado', null),
    (v_org, v_torneo_2027, '6', make_timestamptz(2027, 5, 8, 21, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_juv, v_eq_estud, 'programado', null),

    -- Fecha 7 · sábado 15/05/2027 · Juventud descansa (vuelta)
    (v_org, v_torneo_2027, '7', make_timestamptz(2027, 5, 15, 19, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_estud, v_eq_plaza, 'programado', null),
    (v_org, v_torneo_2027, '7', make_timestamptz(2027, 5, 15, 21, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_ind, v_eq_rowin, 'programado', null),

    -- Fecha 8 · sábado 22/05/2027 · Estudiantes descansa (vuelta)
    (v_org, v_torneo_2027, '8', make_timestamptz(2027, 5, 22, 19, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_juv, v_eq_rowin, 'programado', null),
    (v_org, v_torneo_2027, '8', make_timestamptz(2027, 5, 22, 21, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_ind, v_eq_plaza, 'programado', null),

    -- Fecha 9 · sábado 29/05/2027 · Rowing descansa (vuelta)
    (v_org, v_torneo_2027, '9', make_timestamptz(2027, 5, 29, 19, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_juv, v_eq_plaza, 'programado', null),
    (v_org, v_torneo_2027, '9', make_timestamptz(2027, 5, 29, 21, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_ind, v_eq_estud, 'programado', null),

    -- Fecha 10 · sábado 05/06/2027 · Plaza descansa (vuelta)
    (v_org, v_torneo_2027, '10', make_timestamptz(2027, 6, 5, 19, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_estud, v_eq_rowin, 'programado', null),
    (v_org, v_torneo_2027, '10', make_timestamptz(2027, 6, 5, 21, 0, 0, 'America/Montevideo'), null, 'Sede y anfitrión a confirmar por la liga', v_eq_ind, v_eq_juv, 'programado', null);

  raise notice '0009 listo · Independiente de JL agregado · temporada 2027 con % partidos',
    (select count(*) from partidos where torneo_id = v_torneo_2027);
end $$;
