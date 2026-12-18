import { useEffect, useState, type ChangeEvent, type FormEvent } from 'react';
import { Link } from '@tanstack/react-router';
import { useAuth } from '../context/AuthContext';
import { EMPTY_PROFILE, PROGRAMMING_LANGUAGES, MAX_PRIMARY_SKILLS, BIO_LIMIT, addAdditionalSkill, togglePrimarySkill, cleanProfile, validateProfile, type Profile, type ProfileErrors } from '../utils/profileValidation';
import { getDeveloperProfile, saveDeveloperProfile } from '../services/profileService';
import Icon from '../components/Icon';

type TextProfileField = 'prenom' | 'nom' | 'titreProfessionnel' | 'ville' | 'portfolioUrl';
interface Field { name: TextProfileField; label: string; placeholder: string; required: boolean; maxLength: number; autoComplete?: string; wide?: boolean; type?: string }
const FIELDS: Field[] = [
  { name: 'prenom', label: 'Prénom', placeholder: 'Ex. Camille', required: true, maxLength: 80, autoComplete: 'given-name' },
  { name: 'nom', label: 'Nom', placeholder: 'Ex. Ben Salem', required: true, maxLength: 80, autoComplete: 'family-name' },
  { name: 'titreProfessionnel', label: 'Titre professionnel', placeholder: 'Ex. Développeuse web', required: true, maxLength: 100, wide: true },
  { name: 'ville', label: 'Ville', placeholder: 'Ex. Tunis', required: true, maxLength: 100 },
  { name: 'portfolioUrl', label: 'Portfolio ou GitHub', placeholder: 'https://github.com/mon-profil', required: false, maxLength: 250, wide: true, type: 'url' },
];

export default function CreationProfil() {
  const { user } = useAuth();
  const [form, setForm] = useState<Profile>({ ...EMPTY_PROFILE });
  const [errors, setErrors] = useState<ProfileErrors>({});
  const [status, setStatus] = useState<{ type: 'success' | 'error'; text: string } | null>(null);
  const [saved, setSaved] = useState(false);
  const [isEditing, setIsEditing] = useState(false);
  const [exists, setExists] = useState(false); // le profil existe déjà côté serveur : mise à jour (PUT)
  const [busy, setBusy] = useState(false);
  const [loading, setLoading] = useState(true);
  const [newSkill, setNewSkill] = useState('');

  useEffect(() => {
    let active = true;
    getDeveloperProfile(user).then((profile) => {
      if (!active || !profile) return;
      setForm({ ...EMPTY_PROFILE, ...Object.fromEntries((Object.keys(EMPTY_PROFILE) as (keyof Profile)[]).map((name) => [name, profile[name] ?? EMPTY_PROFILE[name]])) });
      setSaved(true);
      setExists(true);
      setIsEditing(false);
    }).catch((error) => { if (active) setStatus({ type: 'error', text: (error as Error).message }); })
      .finally(() => { if (active) setLoading(false); });
    return () => { active = false; };
  }, [user]);

  function update(event: ChangeEvent<HTMLInputElement | HTMLTextAreaElement>) {
    const { name, value } = event.target;
    setForm((old) => ({ ...old, [name]: value }));
    setErrors((old) => { const next = { ...old }; delete next[name as keyof Profile]; return next; });
    setStatus(null);
    setSaved(false);
  }

  function toggleMainSkill(skill: string) {
    setForm((old) => ({ ...old, competencesPrincipales: togglePrimarySkill(old.competencesPrincipales, skill) }));
    setErrors((old) => {
        const next = { ...old };
          delete next.competencesPrincipales;
            return next;
            });
    setSaved(false);
  }

  function addSkill() {
    const updated = addAdditionalSkill(form.competencesSupplementaires, newSkill);
    if (updated.length !== form.competencesSupplementaires.length) {
      setForm((old) => ({ ...old, competencesSupplementaires: updated }));
      setSaved(false);
    }
    setNewSkill('');
  }

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const nextErrors = validateProfile(form);
    setErrors(nextErrors);
    if (Object.keys(nextErrors).length) {
      setStatus({ type: 'error', text: 'Vérifiez les champs indiqués.' });
      return;
    }
    setBusy(true);
    setStatus(null);
    try {
      await saveDeveloperProfile(cleanProfile(form), user, exists);
      setSaved(true);
      setExists(true);
      setIsEditing(false);
      setStatus({ type: 'success', text: 'Votre profil a bien été enregistré.' });
    } catch (error) {
      setStatus({ type: 'error', text: (error as Error).message || 'Enregistrement impossible.' });
    } finally { setBusy(false); }
  }

  let portfolioLink: string | null = null;
  try {
    const url = new URL(form.portfolioUrl.trim());
    if (url.protocol === 'https:' || url.protocol === 'http:') portfolioLink = url.href;
  } catch { /* portfolio facultatif */ }
  const fullName = [form.prenom.trim(), form.nom.trim()].filter(Boolean).join(' ') || 'Votre nom';
  const initials = ((form.prenom.trim().charAt(0) || '') + (form.nom.trim().charAt(0) || '')).toUpperCase() || 'DD';

  return <div className="page profile-page">
    <div className="page-heading profile-head">
      <div><p className="eyebrow">ESPACE DÉVELOPPEUR / PROFIL</p><h1>Mon profil</h1><p>Présentez-vous aux organisations avec des informations claires et à jour.</p></div>
      <Link className="quiet-link" to="/developpeur"><span aria-hidden="true">←</span> Tableau de bord</Link>
    </div>
    {exists && saved && !isEditing ? <section className="panel profile-readonly-panel">
      <div className="profile-readonly-heading">
        <div><p className="eyebrow">PROFIL ENREGISTRÉ</p><h2>{fullName}</h2><p>{form.titreProfessionnel || 'Titre professionnel non renseigné'} · {form.ville}</p></div>
        <button className="button button--primary" type="button" onClick={() => setIsEditing(true)}><Icon name="edit" size={17}/> Modifier mon profil</button>
      </div>
      <div className="profile-readonly-content">
        <div><h3>Description</h3><p>{form.description || 'Aucune description renseignée.'}</p></div>
        <div><h3>Biographie</h3><p>{form.bio || 'Aucune biographie renseignée.'}</p></div>
        <div><h3>Compétences principales</h3><div className="skill-choice-list">{form.competencesPrincipales.length ? form.competencesPrincipales.map((skill) => <span className="skill-choice skill-choice--selected" key={skill}>{skill}</span>) : <p>Aucune compétence principale renseignée.</p>}</div></div>
        <div><h3>Compétences supplémentaires</h3><div className="skill-choice-list">{form.competencesSupplementaires.length ? form.competencesSupplementaires.map((skill) => <span className="skill-choice skill-choice--selected" key={skill}>{skill}</span>) : <p>Aucune compétence supplémentaire renseignée.</p>}</div></div>
        <div><h3>Portfolio / GitHub</h3>{portfolioLink ? <a className="text-link" href={portfolioLink} target="_blank" rel="noopener noreferrer">{portfolioLink}</a> : <p>Non renseigné</p>}</div>
        <div><h3>Email du compte</h3><p>{user?.email || '—'}</p></div>
      </div>
    </section> : <div className="profile-grid">
      <form className="panel form-panel" onSubmit={submit} noValidate>
        <div className="panel-heading"><div><h2>Informations personnelles</h2><p>Les champs marqués d'un astérisque sont obligatoires.</p></div></div>
        <div className="fields-grid">
          {FIELDS.map((field) => <div key={field.name} className={`field ${field.wide ? 'field--wide' : ''}`}>
            <label htmlFor={field.name}>{field.label} {field.required && <span className="required">*</span>}</label>
            <input id={field.name} name={field.name} value={form[field.name] || ''} onChange={update}
              type={field.type || 'text'} placeholder={field.placeholder} autoComplete={field.autoComplete || 'off'}
              maxLength={field.maxLength} disabled={busy || loading} aria-invalid={Boolean(errors[field.name])}
              aria-describedby={errors[field.name] ? `${field.name}-error` : undefined} />
            {errors[field.name] && <span id={`${field.name}-error`} className="field-error" role="alert">{errors[field.name]}</span>}
          </div>)}
          <div className="field field--wide"><label htmlFor="account-email">Email du compte</label><input id="account-email" readOnly value={user?.email || ''} className="readonly-input" /></div>
        </div>
        {status && <div className={`form-status form-status--${status.type}`} role="status"><Icon name={status.type === 'success' ? 'check' : 'alert'} size={18}/>{status.text}</div>}
        <section className="profile-extra-section">
          <div className="profile-section-heading"><h3>Description</h3><span>{form.description.length}/2000</span></div>
          <div className="field field--wide">
            <textarea id="description" name="description" value={form.description} onChange={update} maxLength={2000}
              placeholder="Décrivez vos expériences, vos projets et vos domaines d'expertise…" rows={5} disabled={busy || loading} />
            {errors.description && <span className="field-error">{errors.description}</span>}
          </div>
        </section>
        <section className="profile-extra-section">
          <div className="profile-section-heading"><h3>Biographie</h3><span>{form.bio.length}/{BIO_LIMIT}</span></div>
          <div className="field field--wide">
            <textarea id="bio" name="bio" value={form.bio} onChange={update} maxLength={BIO_LIMIT}
              placeholder="Présentez votre parcours, vos domaines d'intérêt et vos objectifs…" rows={5} disabled={busy || loading} />
          </div>
        </section>
        <section className="profile-extra-section">
          <div className="profile-section-heading"><h3>Compétences principales</h3><span>{form.competencesPrincipales.length}/{MAX_PRIMARY_SKILLS}</span></div>
          <p className="skills-help">Sélectionnez jusqu'à 5 langages de programmation.</p>
          <div className="skill-choice-list">
            {PROGRAMMING_LANGUAGES.map((skill) => <button key={skill} type="button"
              className={`skill-choice ${form.competencesPrincipales.includes(skill) ? 'skill-choice--selected' : ''}`}
              aria-pressed={form.competencesPrincipales.includes(skill)} disabled={busy || loading || (!form.competencesPrincipales.includes(skill) && form.competencesPrincipales.length >= MAX_PRIMARY_SKILLS)}
              onClick={() => toggleMainSkill(skill)}>{skill}</button>)}
          </div>
          {errors.competencesPrincipales && <span className="field-error">{errors.competencesPrincipales}</span>}
        </section>
        <section className="profile-extra-section">
          <h3>Compétences supplémentaires</h3>
          <p className="skills-help">Ajoutez vos frameworks, outils et autres savoir-faire.</p>
          <div className="additional-skill-entry">
            <input aria-label="Nouvelle compétence supplémentaire" value={newSkill} onChange={(event) => setNewSkill(event.target.value)}
              onKeyDown={(event) => { if (event.key === 'Enter') { event.preventDefault(); addSkill(); } }}
              placeholder="Ex. React, Spring Boot, Docker…" disabled={busy || loading} />
            <button className="button button--quiet" type="button" onClick={addSkill} disabled={busy || loading || !newSkill.trim()}>Ajouter</button>
          </div>
          <div className="skill-choice-list skill-choice-list--extra">
            {form.competencesSupplementaires.map((skill) => <button key={skill} type="button" className="skill-choice skill-choice--selected"
              onClick={() => { setForm((old) => ({ ...old, competencesSupplementaires: old.competencesSupplementaires.filter((item) => item !== skill) })); setSaved(false); }}
              aria-label={`Supprimer ${skill}`}>{skill} <span aria-hidden="true">×</span></button>)}
          </div>
        </section>
        <div className="form-footer"><button className="button button--primary" type="submit" disabled={busy || loading}>{busy ? 'Enregistrement…' : exists ? 'Enregistrer les modifications' : 'Enregistrer le profil'} <Icon name="arrow" size={17}/></button></div>
      </form>
      <aside className="panel preview-panel">
        <div className="preview-top"><span className="preview-caption">APERÇU DU PROFIL</span>{saved && <span className="saved-tag"><Icon name="check" size={14}/> Enregistré</span>}</div>
        <div className="preview-avatar" aria-hidden="true">{initials}</div>
        <h2>{fullName}</h2>
        <p className="preview-title">{form.titreProfessionnel.trim() || 'Titre professionnel'}</p>
        <div className="preview-separator" />
        <dl><dt>Localisation</dt><dd>{form.ville.trim() || 'Non renseignée'}</dd><dt>Email</dt><dd>{user?.email || '—'}</dd></dl>
        {form.bio.trim() && <p className="preview-bio">{form.bio.trim()}</p>}
        {form.competencesPrincipales.length > 0 && <div className="preview-skills">{form.competencesPrincipales.map((skill) => <span key={skill}>{skill}</span>)}</div>}
        {portfolioLink && <a className="text-link preview-link" target="_blank" rel="noopener noreferrer" href={portfolioLink}>Voir mon portfolio <Icon name="arrow" size={15}/></a>}
      </aside>
    </div>}
  </div>;
}
