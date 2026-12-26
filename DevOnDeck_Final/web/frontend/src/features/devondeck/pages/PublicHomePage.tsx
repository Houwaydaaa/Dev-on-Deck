
import { Link } from "@tanstack/react-router";
import "../styles/PublicHomePage.css";

export default function PublicHomePage() {
  return (
    <main className="public-home">
      {/* Navigation principale */}
      <header className="public-home__nav">
        <Link to="/" className="public-home__logo" aria-label="DevOnDeck - Accueil">
          <span className="public-home__logo-icon">D</span>
          <span>
            Dev<span>On</span>Deck
          </span>
        </Link>

        <nav className="public-home__nav-links" aria-label="Navigation principale">
          <a href="#accueil">Accueil</a>
          <a href="#fonctionnement">Comment ça marche</a>
          <Link to="/offres">Offres d'emploi</Link>
          <Link to="/developpeurs">Développeurs</Link>
        </nav>

        <div className="public-home__nav-actions">
          {/* Connexion : accès aux comptes existants */}
          <Link to="/connexion" className="public-home__nav-login">
            Se connecter
          </Link>

          {/* Inscription : création d'un nouveau compte */}
          <Link to="/inscription" className="public-home__nav-register">
            Rejoindre la plateforme <span aria-hidden="true">↗</span>
          </Link>
        </div>
      </header>

      {/* Section d'accueil */}
      <section className="public-home__hero" id="accueil">
        <div className="public-home__hero-inner">
          <div className="public-home__hero-content">
            <div className="public-home__eyebrow">
              <span className="public-home__eyebrow-dot" />
              LA RENCONTRE ENTRE TALENTS ET OPPORTUNITÉS
            </div>

            <h1>
              Le talent tech mérite
              <br />
              <span>la bonne opportunité.</span>
            </h1>

            <p className="public-home__hero-description">
              DevOnDeck rapproche les développeurs et les organisations.
              Découvrez des offres d'emploi, explorez des profils et donnez
              une nouvelle dimension à vos projets.
            </p>

            <div className="public-home__actions">
              <Link
                to="/offres"
                className="public-home__button public-home__button--primary"
              >
                Découvrir les offres <span aria-hidden="true">→</span>
              </Link>

              <Link
                to="/developpeurs"
                className="public-home__button public-home__button--secondary"
              >
                Explorer les talents
              </Link>
            </div>

            <div className="public-home__hero-note">
              <span className="public-home__note-check">✓</span>
              Une plateforme pensée pour l'écosystème tech.
            </div>
          </div>

          {/* Illustration de l'espace de recrutement */}
          <div className="public-home__visual" aria-label="Aperçu illustratif de DevOnDeck">
            <div className="public-home__visual-glow" />

            <div className="public-home__dashboard">
              <div className="public-home__dashboard-top">
                <div className="public-home__dashboard-brand">
                  <span className="public-home__mini-logo">D</span>
                  <span>DevOnDeck</span>
                </div>
                <span className="public-home__dashboard-status">
                  <span /> Espace talents
                </span>
              </div>

              <div className="public-home__dashboard-body">
                <span className="public-home__dashboard-label">
                  VOTRE PROCHAINE ÉTAPE
                </span>
                <h2>Construisez votre avenir dans la tech.</h2>
                <p>
                  Les bonnes compétences. Les bonnes rencontres. Les bonnes
                  opportunités.
                </p>

                <div className="public-home__dashboard-search">
                  <span aria-hidden="true">⌕</span>
                  <span>Rechercher une opportunité...</span>
                  <span className="public-home__search-arrow">→</span>
                </div>

                <div className="public-home__dashboard-bottom">
                  <div className="public-home__dashboard-card">
                    <span className="public-home__dashboard-card-icon">⌘</span>
                    <div>
                      <strong>Développeurs</strong>
                      <small>Valorisez vos compétences</small>
                    </div>
                  </div>

                  <div className="public-home__dashboard-card">
                    <span className="public-home__dashboard-card-icon public-home__dashboard-card-icon--rose">
                      ↗
                    </span>
                    <div>
                      <strong>Organisations</strong>
                      <small>Trouvez vos talents</small>
                    </div>
                  </div>
                </div>
              </div>
            </div>

            <div className="public-home__floating-card public-home__floating-card--top">
              <span className="public-home__floating-icon">✦</span>
              <div>
                <strong>Vos ambitions</strong>
                <small>Rencontrent les opportunités</small>
              </div>
            </div>

            <div className="public-home__floating-card public-home__floating-card--bottom">
              <span className="public-home__floating-check">✓</span>
              <div>
                <strong>Un espace pour chacun</strong>
                <small>Développeur · Organisation</small>
              </div>
            </div>
          </div>
        </div>

        <div className="public-home__hero-decoration" />
      </section>

      {/* Bandeau de présentation */}
      <section className="public-home__intro">
        <p>
          <span>DEVONDECK</span> — Une plateforme, deux communautés, un même
          objectif : faire avancer les projets et les carrières.
        </p>
      </section>

      {/* Présentation des deux espaces */}
      <section className="public-home__audiences" id="fonctionnement">
        <div className="public-home__section-heading">
          <span className="public-home__section-kicker">UN ESPACE POUR CHACUN</span>
          <h2>
            Votre parcours commence
            <br />
            <span>au bon endroit.</span>
          </h2>
          <p>
            Que vous soyez à la recherche d'une opportunité ou d'un nouveau
            talent, DevOnDeck vous accompagne.
          </p>
        </div>

        <div className="public-home__audience-grid">
          <article className="public-home__audience-card public-home__audience-card--developer">
            <div className="public-home__audience-top">
              <span className="public-home__audience-icon">⌘</span>
              <span className="public-home__audience-number">01 / TALENTS</span>
            </div>

            <h3>Vous êtes développeur ?</h3>
            <p>
              Mettez en valeur vos compétences, explorez les opportunités
              professionnelles et trouvez un projet qui vous correspond.
            </p>

            <ul>
              <li><span>✓</span> Découvrez des offres d'emploi</li>
              <li><span>✓</span> Présentez vos compétences</li>
              <li><span>✓</span> Faites évoluer votre carrière</li>
            </ul>

            <Link to="/offres" className="public-home__audience-link">
              Trouver une opportunité <span aria-hidden="true">→</span>
            </Link>
          </article>

          <article className="public-home__audience-card public-home__audience-card--company">
            <div className="public-home__audience-top">
              <span className="public-home__audience-icon">◈</span>
              <span className="public-home__audience-number">02 / RECRUTEURS</span>
            </div>

            <h3>Vous représentez une organisation ?</h3>
            <p>
              Accédez à des profils de développeurs, identifiez les compétences
              recherchées et développez votre équipe.
            </p>

            <ul>
              <li><span>✓</span> Explorez les profils disponibles</li>
              <li><span>✓</span> Identifiez les compétences clés</li>
              <li><span>✓</span> Facilitez vos recrutements</li>
            </ul>

            <Link to="/developpeurs" className="public-home__audience-link">
              Explorer les développeurs <span aria-hidden="true">→</span>
            </Link>
          </article>
        </div>
      </section>

      {/* Fonctionnement */}
      <section className="public-home__steps">
        <div className="public-home__steps-heading">
          <span className="public-home__section-kicker">SIMPLE ET ACCESSIBLE</span>
          <h2>Comment fonctionne DevOnDeck ?</h2>
          <p>Quelques étapes pour commencer votre expérience.</p>
        </div>

        <div className="public-home__steps-grid">
          <article className="public-home__step">
            <span className="public-home__step-number">01</span>
            <div className="public-home__step-icon">◎</div>
            <h3>Découvrez</h3>
            <p>
              Parcourez les offres d'emploi et les profils de développeurs
              accessibles sur la plateforme.
            </p>
          </article>

          <article className="public-home__step">
            <span className="public-home__step-number">02</span>
            <div className="public-home__step-icon">✧</div>
            <h3>Connectez-vous</h3>
            <p>
              Accédez à votre espace personnel selon votre profil :
              développeur ou organisation.
            </p>
          </article>

          <article className="public-home__step">
            <span className="public-home__step-number">03</span>
            <div className="public-home__step-icon">↗</div>
            <h3>Avancez</h3>
            <p>
              Explorez les fonctionnalités de votre espace et concrétisez
              vos objectifs professionnels.
            </p>
          </article>
        </div>
      </section>

      {/* Appel à l'action final */}
      <section className="public-home__cta">
        <div className="public-home__cta-content">
          <span>PRÊT À COMMENCER ?</span>
          <h2>
            La prochaine opportunité
            <br />
            pourrait être ici.
          </h2>
          <p>
            Explorez DevOnDeck et faites le premier pas vers votre prochain
            projet ou votre prochain talent.
          </p>

          {/* Le bouton final mène vers l'inscription */}
          <Link to="/inscription" className="public-home__cta-button">
            Accéder à DevOnDeck <span aria-hidden="true">→</span>
          </Link>
        </div>

        <div className="public-home__cta-decoration" aria-hidden="true">
          D
        </div>
      </section>

      {/* Pied de page */}
      <footer className="public-home__footer">
        <div className="public-home__footer-main">
          <div className="public-home__footer-brand">
            <Link to="/" className="public-home__logo public-home__logo--footer">
              <span className="public-home__logo-icon">D</span>
              <span>
                Dev<span>On</span>Deck
              </span>
            </Link>

            <p>
              Connecter les développeurs aux organisations et les talents
              aux opportunités.
            </p>
          </div>

          <div className="public-home__footer-column">
            <h3>Explorer</h3>
            <Link to="/offres">Offres d'emploi</Link>
            <Link to="/developpeurs">Développeurs</Link>
          </div>

          <div className="public-home__footer-column">
            <h3>Votre espace</h3>
            <Link to="/connexion">Se connecter</Link>
            <Link to="/inscription">Rejoindre DevOnDeck</Link>
          </div>
        </div>

        <div className="public-home__footer-bottom">
          <span>© {new Date().getFullYear()} DevOnDeck. Tous droits réservés.</span>
          <span>Connecter les talents aux opportunités.</span>
        </div>
      </footer>
    </main>
  );
}
