package com.devondeck.config;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

import org.springframework.boot.CommandLineRunner;

import com.devondeck.entity.OffreEmploi;
import com.devondeck.repository.OffreEmploiRepository;

/**
 * Au démarrage : si la table des offres est vide, insère les offres d'exemple de la première version
 * de la rubrique (sans interface de publication pour l'instant, les organisations ne peuvent pas encore en créer).
 */
//@Component
public class OffreEmploiInitializer implements CommandLineRunner {

    private final OffreEmploiRepository repository;

    public OffreEmploiInitializer(OffreEmploiRepository repository) {
        this.repository = repository;
    }

    @Override
    public void run(String... args) {
        if (repository.count() > 0) return;
        repository.saveAll(offresDExemple());
    }

    static List<OffreEmploi> offresDExemple() {
        List<OffreEmploi> offres = new ArrayList<>();
        ajouter(offres, "Développeur Java Junior", "Tech Solutions", "Tunis",
                "Développement et maintenance des applications Java.",
                "Entreprise spécialisée dans le développement de solutions informatiques.",
                "CDI", "Présentiel", "0 à 2 ans", "Indéterminée",
                "1 500 - 2 000 DT / mois", LocalDate.of(2026, 11, 20), LocalDate.of(2026, 12, 20),
                "Nous recherchons un développeur Java pour rejoindre notre équipe technique et participer au développement d'applications professionnelles.",
                List.of("Développer des applications avec Java et Spring Boot.", "Concevoir et maintenir des API REST.", "Participer à la gestion des bases de données.", "Tester et corriger les anomalies.", "Collaborer avec les équipes techniques."),
                List.of("Licence ou diplôme en informatique.", "Bonne connaissance de Java.", "Connaissance de Spring Boot et SQL.", "Esprit d'équipe et capacité d'analyse."),
                List.of("Java", "Spring Boot", "PostgreSQL", "Git", "REST API"),
                List.of("Formation et accompagnement.", "Possibilités d'évolution professionnelle.", "Environnement collaboratif."));
        ajouter(offres, "Développeur Frontend React", "Digital Agency", "Bizerte",
                "Création et amélioration des interfaces web.",
                "Agence spécialisée dans les solutions digitales et les expériences web.",
                "CDI", "Hybride", "1 à 2 ans", "Indéterminée",
                "1 600 - 2 200 DT / mois", LocalDate.of(2026, 11, 19), LocalDate.of(2026, 12, 19),
                "Nous recherchons un développeur Frontend React pour concevoir des interfaces web modernes, responsives et faciles à utiliser.",
                List.of("Développer des interfaces avec React.js.", "Intégrer des maquettes UI/UX.", "Améliorer les performances des applications.", "Assurer la compatibilité mobile.", "Collaborer avec les développeurs Backend."),
                List.of("Formation en informatique.", "Maîtrise de JavaScript et React.", "Connaissance de HTML et CSS.", "Notions de Git et API REST."),
                List.of("React", "JavaScript", "HTML", "CSS", "Git"),
                List.of("Possibilité de télétravail.", "Projets digitaux innovants.", "Formation continue."));
        ajouter(offres, "Développeur Backend Python", "IT Services", "Tunis",
                "Développement et gestion des services Backend.",
                "Entreprise spécialisée dans le développement logiciel et les systèmes informatiques.",
                "CDI", "Présentiel", "1 à 3 ans", "Indéterminée",
                "1 700 - 2 400 DT / mois", LocalDate.of(2026, 11, 18), LocalDate.of(2026, 12, 18),
                "Nous recherchons un développeur Backend Python pour concevoir et maintenir des applications performantes.",
                List.of("Développer des API avec Python et Django.", "Concevoir et gérer les bases de données.", "Assurer la sécurité des applications.", "Optimiser les performances Backend.", "Collaborer avec les équipes Frontend."),
                List.of("Diplôme en informatique.", "Bonne connaissance de Python.", "Connaissance de Django et SQL.", "Maîtrise des API REST."),
                List.of("Python", "Django", "PostgreSQL", "SQL", "API REST"),
                List.of("Projets techniques variés.", "Formation professionnelle.", "Possibilités d'évolution."));
        ajouter(offres, "Développeur Full Stack", "Web Innov", "Sousse",
                "Développement des applications web Full Stack.",
                "Entreprise spécialisée dans la création de plateformes web.",
                "CDI", "Hybride", "1 à 3 ans", "Indéterminée",
                "1 800 - 2 500 DT / mois", LocalDate.of(2026, 11, 17), LocalDate.of(2026, 12, 17),
                "Nous recherchons un développeur Full Stack pour participer au développement de nos applications web.",
                List.of("Développer des interfaces avec React.", "Créer des API Backend.", "Gérer les bases de données.", "Assurer les tests et la maintenance."),
                List.of("Diplôme en informatique.", "Connaissance de React et Node.js.", "Maîtrise de SQL.", "Esprit d'équipe."),
                List.of("React", "Node.js", "JavaScript", "SQL", "Git"),
                List.of("Formation continue.", "Environnement dynamique.", "Possibilité d'évolution."));
        ajouter(offres, "Développeur PHP", "Smart Digital", "Tunis",
                "Développement et maintenance des applications PHP.",
                "Agence spécialisée dans les solutions web pour les entreprises.",
                "CDD", "Présentiel", "1 à 2 ans", "12 mois",
                "1 500 - 2 100 DT / mois", LocalDate.of(2026, 11, 16), LocalDate.of(2026, 12, 16),
                "Nous recherchons un développeur PHP pour développer et améliorer nos plateformes web.",
                List.of("Développer des applications PHP.", "Créer et maintenir des API.", "Gérer les bases de données MySQL.", "Corriger les erreurs techniques."),
                List.of("Formation en informatique.", "Bonne connaissance de PHP.", "Connaissance de MySQL.", "Maîtrise de HTML et CSS."),
                List.of("PHP", "MySQL", "HTML", "CSS", "JavaScript"),
                List.of("Projets variés.", "Accompagnement technique.", "Expérience professionnelle enrichissante."));
        ajouter(offres, "Data Analyst", "Data Vision", "Ariana",
                "Analyse des données et création de tableaux de bord.",
                "Entreprise spécialisée dans les projets Data et Business Intelligence.",
                "CDI", "Hybride", "1 à 3 ans", "Indéterminée",
                "1 800 - 2 600 DT / mois", LocalDate.of(2026, 11, 15), LocalDate.of(2026, 12, 15),
                "Nous recherchons un Data Analyst pour analyser les données et transformer les informations en indicateurs utiles à la prise de décision.",
                List.of("Collecter et analyser les données.", "Créer des tableaux de bord.", "Préparer et nettoyer les datasets.", "Développer des rapports Power BI.", "Présenter les résultats."),
                List.of("Licence ou Master en informatique, BI ou Data.", "Bonne connaissance de SQL.", "Maîtrise de Python et Excel.", "Connaissance de Power BI.", "Esprit analytique."),
                List.of("Python", "SQL", "Power BI", "Excel", "Pandas"),
                List.of("Participation à des projets Data.", "Formation professionnelle.", "Possibilité de télétravail."));
        ajouter(offres, "Data Scientist", "AI Solutions", "Tunis",
                "Développement de modèles de Machine Learning.",
                "Entreprise spécialisée dans l'intelligence artificielle et l'analyse avancée des données.",
                "CDI", "Hybride", "2 à 3 ans", "Indéterminée",
                "2 000 - 3 000 DT / mois", LocalDate.of(2026, 11, 14), LocalDate.of(2026, 12, 14),
                "Nous recherchons un Data Scientist pour développer des modèles prédictifs et des solutions basées sur l'intelligence artificielle.",
                List.of("Analyser de grands volumes de données.", "Développer des modèles Machine Learning.", "Évaluer les performances des modèles.", "Préparer et transformer les données.", "Présenter les résultats des analyses."),
                List.of("Formation en informatique ou Data Science.", "Maîtrise de Python.", "Connaissance des algorithmes ML.", "Bonne connaissance des statistiques."),
                List.of("Python", "Machine Learning", "Pandas", "Scikit-learn", "SQL"),
                List.of("Projets innovants en IA.", "Formation spécialisée.", "Évolution professionnelle."));
        ajouter(offres, "Développeur Mobile Flutter", "Mobile Tech", "Sfax",
                "Conception et développement d'applications mobiles.",
                "Entreprise spécialisée dans la conception d'applications mobiles Android et iOS.",
                "CDI", "Présentiel", "1 à 3 ans", "Indéterminée",
                "1 700 - 2 500 DT / mois", LocalDate.of(2026, 11, 13), LocalDate.of(2026, 12, 13),
                "Nous recherchons un développeur Flutter pour créer des applications mobiles performantes et intuitives.",
                List.of("Développer des applications avec Flutter.", "Créer des interfaces mobiles.", "Intégrer des API REST.", "Tester les applications.", "Assurer la maintenance."),
                List.of("Diplôme en informatique.", "Connaissance de Dart et Flutter.", "Notions de Firebase et API REST.", "Esprit d'équipe."),
                List.of("Flutter", "Dart", "Firebase", "REST API", "Git"),
                List.of("Projets mobiles variés.", "Formation technique.", "Possibilité d'évolution."));
        ajouter(offres, "Administrateur Base de Données", "Database Pro", "Tunis",
                "Administration et optimisation des bases de données.",
                "Société spécialisée dans les infrastructures de données et les systèmes d'information.",
                "CDI", "Présentiel", "2 à 4 ans", "Indéterminée",
                "1 900 - 2 700 DT / mois", LocalDate.of(2026, 11, 12), LocalDate.of(2026, 12, 12),
                "Nous recherchons un administrateur de bases de données pour assurer la disponibilité, la sécurité et les performances des systèmes de données.",
                List.of("Administrer les bases de données.", "Gérer les sauvegardes et restaurations.", "Optimiser les requêtes SQL.", "Surveiller les performances.", "Assurer la sécurité des données."),
                List.of("Diplôme en informatique.", "Maîtrise de SQL.", "Connaissance de PostgreSQL ou Oracle.", "Connaissance des sauvegardes."),
                List.of("SQL", "PostgreSQL", "Oracle", "PL/SQL", "Database"),
                List.of("Environnement technique.", "Formation continue.", "Responsabilités évolutives."));
        ajouter(offres, "Ingénieur DevOps", "Cloud Systems", "Ariana",
                "Automatisation et gestion des infrastructures Cloud.",
                "Entreprise spécialisée dans les infrastructures Cloud et les solutions DevOps.",
                "CDI", "Hybride", "2 à 4 ans", "Indéterminée",
                "2 000 - 3 000 DT / mois", LocalDate.of(2026, 11, 11), LocalDate.of(2026, 12, 11),
                "Nous recherchons un ingénieur DevOps pour automatiser les processus de développement et de déploiement.",
                List.of("Automatiser les déploiements.", "Gérer les environnements Cloud.", "Mettre en place des pipelines CI/CD.", "Surveiller les applications.", "Améliorer la disponibilité des systèmes."),
                List.of("Formation en informatique.", "Connaissance de Linux.", "Maîtrise de Git et Docker.", "Notions de CI/CD et Cloud."),
                List.of("Docker", "Linux", "Git", "CI/CD", "Cloud"),
                List.of("Projets Cloud modernes.", "Formation technique.", "Évolution de carrière."));
        ajouter(offres, "Développeur Angular", "Soft Innov", "Monastir",
                "Développement d'applications web avec Angular.",
                "Société de développement logiciel spécialisée dans les applications web professionnelles.",
                "CDD", "Présentiel", "1 à 3 ans", "18 mois",
                "1 600 - 2 300 DT / mois", LocalDate.of(2026, 11, 10), LocalDate.of(2026, 12, 10),
                "Nous recherchons un développeur Angular pour participer au développement et à l'amélioration de nos applications web.",
                List.of("Développer des composants Angular.", "Créer des interfaces responsives.", "Connecter les applications aux API.", "Corriger les bugs.", "Participer aux revues de code."),
                List.of("Diplôme en informatique.", "Connaissance d'Angular et TypeScript.", "Maîtrise de HTML et CSS.", "Connaissance des API REST."),
                List.of("Angular", "TypeScript", "HTML", "CSS", "REST API"),
                List.of("Projets web professionnels.", "Accompagnement technique.", "Développement des compétences."));
        ajouter(offres, "Développeur Spring Boot", "Enterprise Solutions", "Tunis",
                "Conception et développement des applications Backend Java.",
                "Entreprise spécialisée dans les solutions logicielles destinées aux professionnels.",
                "Freelance", "À distance", "2 à 4 ans", "6 mois renouvelables",
                "Selon mission", LocalDate.of(2026, 11, 9), LocalDate.of(2026, 12, 9),
                "Nous recherchons un développeur Spring Boot pour participer à la conception de services Backend et d'API professionnelles.",
                List.of("Développer des API avec Spring Boot.", "Gérer les entités et relations JPA.", "Connecter les applications à PostgreSQL.", "Tester les API avec Postman.", "Documenter les développements."),
                List.of("Formation en informatique.", "Bonne maîtrise de Java.", "Connaissance de Spring Boot et JPA.", "Maîtrise de PostgreSQL.", "Autonomie et organisation."),
                List.of("Java", "Spring Boot", "JPA", "PostgreSQL", "Postman"),
                List.of("Travail à distance.", "Mission professionnelle.", "Collaboration avec une équipe technique."));
        return offres;
    }

    private static void ajouter(List<OffreEmploi> offres, String titre, String entreprise, String lieu,
                                String descriptionCourte, String descriptionEntreprise,
                                String typeContrat, String modeTravail, String experience, String duree,
                                String salaire, LocalDate datePublication, LocalDate dateLimite,
                                String descriptionDetaillee, List<String> missions, List<String> profil,
                                List<String> competences, List<String> avantages) {
        OffreEmploi o = new OffreEmploi();
        o.setTitre(titre);
        o.setEntreprise(entreprise);
        o.setLieu(lieu);
        o.setDescriptionCourte(descriptionCourte);
        o.setDescriptionEntreprise(descriptionEntreprise);
        o.setTypeContrat(typeContrat);
        o.setModeTravail(modeTravail);
        o.setExperience(experience);
        o.setDuree(duree);
        o.setSalaire(salaire);
        o.setDatePublication(datePublication);
        o.setDateLimite(dateLimite);
        o.setDescriptionDetaillee(descriptionDetaillee);
        o.setMissions(String.join("\n", missions));
        o.setProfilRecherche(String.join("\n", profil));
        o.setCompetences(String.join("\n", competences));
        o.setAvantages(String.join("\n", avantages));
        offres.add(o);
    }
}
