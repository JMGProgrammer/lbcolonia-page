-- ============================================================================
-- 0010 · Actualizar datos del club Independiente de JL (preview 2027)
--
-- Datos de preview para posible plan de proyecto completo. No son definitivos:
--   · Colores aproximados de camiseta (azul y rojo) [a confirmar con la liga]
--   · Gimnasio siguiendo el patrón de los demás clubes
--   · Sin fichas ni fechas originales (aún sin confirmar)
--
-- Convención (Docs/02 §6): 0001 no se toca; los cambios van en migraciones nuevas.
-- ============================================================================

do $$
declare
  v_org uuid := 'a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11';
begin
  update clubes
  set
    color1 = '#1e40af',   -- azul aproximado de camiseta [a confirmar con la liga]
    color2 = '#dc2626',   -- rojo aproximado de camiseta [a confirmar con la liga]
    gimnasio = 'Gimnasio CAI (Club Atletico Independiente) [a confirmar con la liga]'
  where org_id = v_org and slug = 'independiente-jl';

  raise notice '010 listo · Independiente de JL actualizado (preview)';
end $$;
