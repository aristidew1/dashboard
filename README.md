# Aristide Works — Dashboard

Portfolio statique présentant les productions publiques d’Aristide.

## Développement local

Le site n’a aucune dépendance. Il suffit de servir le dossier `public` :

```sh
python3 -m http.server 8080 --directory public
```

Puis ouvrir <http://localhost:8080>.

## Déploiement sur le VPS

Les domaines de production restent `aristidew.com` et `www.aristidew.com`.
Les domaines `aristidew.com` et `www.aristidew.com` servent le dashboard depuis
le VPS en HTTPS depuis le 12 novembre 2026. Les DNS ont été basculés chez
Porkbun et les certificats publics Let’s Encrypt sont émis et vérifiés.
Le dashboard est déjà accessible sur <https://tmp-aris.vie-core.com>.
L’application `poker.aristidew.com` est également installée sur le VPS, depuis
son propre dépôt local dans `/root/Project/Aris/poker_card__`. Sa bascule DNS est
effectuée et son certificat HTTPS vérifié ; sa procédure figure dans son README.

Le site est servi directement par Caddy : aucun build, conteneur, serveur Node
ou secret n’est nécessaire. Le code reste dans
`/root/Project/Aris/dashboard` ; seuls les fichiers de `public/` sont publiés
dans `/srv/aris-dashboard/current`.

### Publier une version

Depuis le VPS, après revue des changements :

```sh
cd /root/Project/Aris/dashboard
git pull --ff-only
sudo bash deploy/deploy.sh
```

Le script crée une version dans `/srv/aris-dashboard/releases/`, puis remplace
le lien `current` atomiquement. Il conserve la version précédente via `previous`.
Les fichiers du dépôt et sa configuration Git ne sont jamais exposés.

### Configuration initiale de Caddy

```sh
sudo install -m 0644 deploy/dashboard.caddy /etc/caddy/aris-dashboard.caddy
sudo install -m 0644 deploy/domains.caddy /etc/caddy/aris-dashboard-domains.caddy
```

Importer ces fichiers depuis `/etc/caddy/Caddyfile` :

```caddyfile
import /etc/caddy/aris-dashboard.caddy
import /etc/caddy/aris-dashboard-domains.caddy

tmp-aris.vie-core.com {
    import aris-dashboard
}
```

Le fichier `deploy/domains.caddy` associe `aristidew.com` et `www.aristidew.com`
au dashboard. Retirer tout ancien bloc Caddy couvrant ces mêmes domaines avant
d’ajouter les imports.

```sh
sudo caddy validate --config /etc/caddy/Caddyfile
sudo systemctl reload caddy
```

### Bascule DNS chez Porkbun

Dans la gestion DNS de `aristidew.com`, remplacer les deux entrées du site :

| Type | Hôte dans Porkbun | Valeur |
| --- | --- | --- |
| A | vide (domaine racine) | `13.140.145.178` |
| CNAME | `www` | `aristidew.com` |
| CNAME | `poker` | `aristidew.com` |

La première entrée a remplacé l’adresse Vercel `216.198.79.1` ; le CNAME `www`
remplace `4c14e64d2bcaa241.vercel-dns-017.com` et celui de `poker` remplace
`61741b6a41b816af.vercel-dns-017.com`. Un TTL de 600 secondes convient.
Au moment de la préparation, aucun enregistrement AAAA n’est publié pour ces
deux noms. Conserver les autres entrées, notamment MX et TXT.
Ne pas modifier les serveurs de noms.

Les trois domaines ont été vérifiés en HTTPS après la bascule DNS, ainsi que
le parcours dashboard → `/poker` → formulaire de connexion de l’application.
Caddy a obtenu les certificats via HTTP-01, sans utiliser les deux anciens TXT
`_acme-challenge.aristidew.com` présents dans la zone DNS.

Caddy gère le HTTPS et le renouvellement du certificat. Le snippet reproduit
les en-têtes de sécurité et la redirection temporaire `/poker` vers
`https://poker.aristidew.com`. Cette application utilise un dépôt et un
hébergement distincts ; déployer le dashboard ne migre pas l’application Poker.

### Revenir à la version précédente

```sh
sudo bash -c 'cd /srv/aris-dashboard && ln -s "$(readlink previous)" .rollback && mv -Tf .rollback current'
```

Les anciennes versions restent sur disque pour permettre un retour arrière.
Après chaque publication, vérifier la page, ses ressources et `/poker`.
Conserver Vercel jusqu’à la validation du domaine public sur le VPS.

## LibUI

La page <https://aristidew.com/libui/> est servie par le même snippet Caddy,
depuis `/srv/aris-libui/current`. `/libui` redirige vers `/libui/`.
Son code et son script de publication se trouvent dans le dépôt voisin
`/root/Project/Aris/ft_libUI` :

```sh
cd /root/Project/Aris/ft_libUI
sudo bash deploy/deploy.sh
```

Les publications du dashboard et de LibUI sont indépendantes.

## Ancien hébergement Vercel

Importer le dépôt `aristidew1/dashboard` dans Vercel avec le preset **Other**.
Le fichier `vercel.json` publie directement le dossier `public`.

La route `/poker` redirige vers le sous-domaine de production
`https://poker.aristidew.com`.
