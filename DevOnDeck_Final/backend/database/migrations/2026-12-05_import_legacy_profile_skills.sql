-- Import facultatif des profils/compétences de l'ancien projet.
-- À exécuter uniquement si les anciennes tables (users, skills,
-- user_main_skills, additional_skills) coexistent dans la même base.
-- La correspondance se fait par e-mail avec le compte du nouveau modèle.

DO $$
BEGIN
    IF to_regclass('public.users') IS NOT NULL
       AND to_regclass('public.utilisateur') IS NOT NULL
       AND to_regclass('public.profil_developpeur') IS NOT NULL THEN
        EXECUTE 'ALTER TABLE public.profil_developpeur ADD COLUMN IF NOT EXISTS description TEXT';
        EXECUTE $sql$
            INSERT INTO public.profil_developpeur
                (utilisateur_id, prenom, nom, titre_professionnel, ville, bio, description)
            SELECT
                u.id,
                COALESCE(NULLIF(split_part(trim(ancien.full_name), ' ', 1), ''), 'Développeur'),
                COALESCE(NULLIF(trim(regexp_replace(trim(ancien.full_name), '^\S+\s*', '')), ''), 'Non renseigné'),
                COALESCE(NULLIF(trim(ancien.profession), ''), 'Développeur'),
                COALESCE(NULLIF(trim(ancien.location), ''), 'Non renseignée'),
                LEFT(ancien.biography, 500),
                ancien.description
            FROM public.users ancien
            JOIN public.utilisateur u ON LOWER(u.email) = LOWER(ancien.email)
            WHERE u.role = 'DEVELOPPEUR'
            ON CONFLICT (utilisateur_id) DO NOTHING
        $sql$;
    END IF;

    IF to_regclass('public.users') IS NOT NULL
       AND to_regclass('public.skills') IS NOT NULL
       AND to_regclass('public.user_main_skills') IS NOT NULL
       AND to_regclass('public.utilisateur') IS NOT NULL
       AND to_regclass('public.profil_developpeur') IS NOT NULL THEN
        EXECUTE $sql$
            UPDATE public.profil_developpeur profil
            SET competences_principales = selection.skills
            FROM (
                SELECT u.id AS utilisateur_id,
                       string_agg(DISTINCT s.name, E'\n' ORDER BY s.name) AS skills
                FROM public.users ancien
                JOIN public.utilisateur u ON LOWER(u.email) = LOWER(ancien.email)
                JOIN public.user_main_skills ums ON ums.user_id = ancien.id
                JOIN public.skills s ON s.id = ums.skill_id
                WHERE u.role = 'DEVELOPPEUR'
                GROUP BY u.id
            ) selection
            WHERE profil.utilisateur_id = selection.utilisateur_id
        $sql$;
    END IF;

    IF to_regclass('public.users') IS NOT NULL
       AND to_regclass('public.additional_skills') IS NOT NULL
       AND to_regclass('public.utilisateur') IS NOT NULL
       AND to_regclass('public.profil_developpeur') IS NOT NULL THEN
        EXECUTE $sql$
            UPDATE public.profil_developpeur profil
            SET competences_supplementaires = selection.skills
            FROM (
                SELECT u.id AS utilisateur_id,
                       string_agg(DISTINCT trim(a.skill_name), E'\n' ORDER BY trim(a.skill_name)) AS skills
                FROM public.users ancien
                JOIN public.utilisateur u ON LOWER(u.email) = LOWER(ancien.email)
                JOIN public.additional_skills a ON a.user_id = ancien.id
                WHERE u.role = 'DEVELOPPEUR'
                  AND NULLIF(trim(a.skill_name), '') IS NOT NULL
                GROUP BY u.id
            ) selection
            WHERE profil.utilisateur_id = selection.utilisateur_id
        $sql$;
    END IF;
END $$;
