-- Migration: Atualizar trigger handle_new_user para garantir gravação de status allowed: false
-- Data: 2026-11-16
-- Descrição: Quando um usuário solicita cadastro na tela de login, o trigger cria o registro em profiles com allowed = false, role = 'Colaborador', access_level = 'colaborador'

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (
    id,
    email,
    full_name,
    role,
    access_level,
    allowed,
    created_at,
    updated_at
  )
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', 'Novo Usuário'),
    COALESCE(NEW.raw_user_meta_data->>'role', 'Colaborador'),
    COALESCE(NEW.raw_user_meta_data->>'access_level', 'colaborador'),
    COALESCE((NEW.raw_user_meta_data->>'allowed')::boolean, false),
    NOW(),
    NOW()
  )
  ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    full_name = COALESCE(EXCLUDED.full_name, profiles.full_name),
    role = COALESCE(EXCLUDED.role, profiles.role),
    access_level = COALESCE(EXCLUDED.access_level, profiles.access_level),
    allowed = COALESCE(profiles.allowed, false),
    updated_at = NOW();

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Reassociar o trigger à tabela auth.users
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
