
Retranscrivez ici le résultat de votre conception de l'API REST.

## Liste des *Endpoints*

Pour chacun, préciser :
- requête :
  - URL
  - méthode HTTP
  - en-têtes HTTP
  - paramètres d'URL
  - corps de message (et son format)
- réponse :
  - quelle réponse en fonction des cas ?
  - code de statut HTTP
  - corps de message (et son format)

# Conception

## Suite des actions (Jeu)

-  Se connecter ( authentification )
- Liste Utilisateur
- Connexion à la partie
- Initialiser un partie
  - Liste des bateaux
  - est placé ?
  - Placer les bateaux
  - Deplacer les bateaux
  - tout les bateaux placés ?
- Demarrer la partie ( tire au sort celui qui commence )
- Tirer une torpille
- Checker le board
  - Case déjà jouée
  - Out of bound
  - Raté / touché / Coulé ?
- Fin de partie
- Nouvelle Partie 


---

## Authentification

### `POST /auth/login`

**Requête**
- Méthode : `POST`
- URL : `/auth/login`
- En-têtes : `Content-Type: application/json`
- Corps :
```json
{
  "username": "string",
  "password": "string"
}
```

**Réponse**

| Cas | Status | Corps |
|-----|--------|-------|
| Succès | `200 OK` | `{ "token": "jwt_token", "user": { "id": 1, "username": "player1" } }` |
| Identifiants invalides | `401 Unauthorized` | `{ "error": "Invalid credentials" }` |
| Champs manquants | `400 Bad Request` | `{ "error": "Missing fields" }` |

---

### `POST /auth/logout`

**Requête**
- Méthode : `POST`
- En-têtes : `Authorization: Bearer <token>`

**Réponse**

| Cas | Status | Corps |
|-----|--------|-------|
| Succès | `200 OK` | `{ "message": "Logged out" }` |
| Token invalide | `401 Unauthorized` | `{ "error": "Unauthorized" }` |

---

## Utilisateurs

### `GET /users`

**Requête**
- Méthode : `GET`
- En-têtes : `Authorization: Bearer <token>`

**Réponse**

| Cas | Status | Corps |
|-----|--------|-------|
| Succès | `200 OK` | `[ { "id": 1, "username": "player1" }, ... ]` |
| Non authentifié | `401 Unauthorized` | `{ "error": "Unauthorized" }` |

---

### `GET /users/{id}`

**Requête**
- Méthode : `GET`
- En-têtes : `Authorization: Bearer <token>`
- Paramètre d'URL : `id` (entier)

**Réponse**

| Cas | Status | Corps |
|-----|--------|-------|
| Succès | `200 OK` | `{ "id": 1, "username": "player1", "stats": { "wins": 5, "losses": 3 } }` |
| Introuvable | `404 Not Found` | `{ "error": "User not found" }` |

---

## Bateaux

### `GET /ships`

**Requête**
- Méthode : `GET`
- En-têtes : `Authorization: Bearer <token>`

**Réponse**

| Cas | Status | Corps |
|-----|--------|-------|
| Succès | `200 OK` | `[ { "id": 1, "name": "Destroyer", "size": 2 }, ... ]` |

---

### `GET /ships/{id}`

**Requête**
- Méthode : `GET`
- En-têtes : `Authorization: Bearer <token>`
- Paramètre d'URL : `id` (entier)

**Réponse**

| Cas | Status | Corps |
|-----|--------|-------|
| Succès | `200 OK` | `{ "id": 1, "name": "Destroyer", "size": 2 }` |
| Introuvable | `404 Not Found` | `{ "error": "Ship not found" }` |

---

## Parties

### `POST /games` — Créer / Initialiser une partie

**Requête**
- Méthode : `POST`
- En-têtes : `Authorization: Bearer <token>`, `Content-Type: application/json`
- Corps :
```json
{
  "grid_size": 10,
  "ship_count": 5
}
```

**Réponse**

| Cas | Status | Corps |
|-----|--------|-------|
| Succès | `201 Created` | `{ "game_id": "abc123", "status": "waiting", "grid_size": 10 }` |
| Paramètres invalides | `400 Bad Request` | `{ "error": "Invalid parameters" }` |

---

### `POST /games/{game_id}/join` — Rejoindre une partie

**Requête**
- Méthode : `POST`
- En-têtes : `Authorization: Bearer <token>`
- Paramètre d'URL : `game_id`

**Réponse**

| Cas | Status | Corps |
|-----|--------|-------|
| Succès | `200 OK` | `{ "game_id": "abc123", "players": ["player1", "player2"] }` |
| Partie pleine | `409 Conflict` | `{ "error": "Game is full" }` |
| Introuvable | `404 Not Found` | `{ "error": "Game not found" }` |

---

### `GET /games/{game_id}/ships` — Liste des bateaux de la partie

**Requête**
- Méthode : `GET`
- En-têtes : `Authorization: Bearer <token>`
- Paramètre d'URL : `game_id`

**Réponse**

| Cas | Status | Corps |
|-----|--------|-------|
| Succès | `200 OK` | `[ { "ship_id": 1, "name": "Destroyer", "size": 2, "placed": false }, ... ]` |

---

### `POST /games/{game_id}/ships/{ship_id}/place` — Placer un bateau

**Requête**
- Méthode : `POST`
- En-têtes : `Authorization: Bearer <token>`, `Content-Type: application/json`
- Paramètres d'URL : `game_id`, `ship_id`
- Corps :
```json
{
  "x": 3,
  "y": 5,
  "orientation": "horizontal"
}
```

**Réponse**

| Cas | Status | Corps |
|-----|--------|-------|
| Succès | `200 OK` | `{ "ship_id": 1, "placed": true, "position": { "x": 3, "y": 5, "orientation": "horizontal" } }` |
| Hors limites | `400 Bad Request` | `{ "error": "Out of bounds" }` |
| Chevauchement | `409 Conflict` | `{ "error": "Overlapping ship" }` |

---

### `PATCH /games/{game_id}/ships/{ship_id}/move` — Déplacer un bateau

**Requête**
- Méthode : `PATCH`
- En-têtes : `Authorization: Bearer <token>`, `Content-Type: application/json`
- Paramètres d'URL : `game_id`, `ship_id`
- Corps :
```json
{
  "x": 4,
  "y": 6,
  "orientation": "vertical"
}
```

**Réponse**

| Cas | Status | Corps |
|-----|--------|-------|
| Succès | `200 OK` | `{ "ship_id": 1, "position": { "x": 4, "y": 6, "orientation": "vertical" } }` |
| Partie déjà démarrée | `403 Forbidden` | `{ "error": "Cannot move ships after game start" }` |
| Hors limites | `400 Bad Request` | `{ "error": "Out of bounds" }` |

---

### `GET /games/{game_id}/ready` — Tous les bateaux sont-ils placés ?

**Requête**
- Méthode : `GET`
- En-têtes : `Authorization: Bearer <token>`
- Paramètre d'URL : `game_id`

**Réponse**

| Cas | Status | Corps |
|-----|--------|-------|
| Tous placés | `200 OK` | `{ "ready": true }` |
| Pas encore | `200 OK` | `{ "ready": false, "remaining": 2 }` |

---

### `POST /games/{game_id}/start` — Démarrer la partie

**Requête**
- Méthode : `POST`
- En-têtes : `Authorization: Bearer <token>`
- Paramètre d'URL : `game_id`

**Réponse**

| Cas | Status | Corps |
|-----|--------|-------|
| Succès | `200 OK` | `{ "status": "started", "first_player": "player2" }` |
| Bateaux non placés | `400 Bad Request` | `{ "error": "All ships must be placed first" }` |
| Pas assez de joueurs | `400 Bad Request` | `{ "error": "Waiting for opponent" }` |

---

### `POST /games/{game_id}/fire` — Tirer une torpille

**Requête**
- Méthode : `POST`
- En-têtes : `Authorization: Bearer <token>`, `Content-Type: application/json`
- Paramètre d'URL : `game_id`
- Corps :
```json
{
  "x": 5,
  "y": 7,
  "missile_type": "standard"
}
```

> `missile_type` peut valoir : `standard`, `double`, `cross`, `column`, `row`

**Réponse**

| Cas | Status | Corps |
|-----|--------|-------|
| Raté | `200 OK` | `{ "result": "miss", "x": 5, "y": 7, "bonus_missile": null }` |
| Touché | `200 OK` | `{ "result": "hit", "ship": "Destroyer", "bonus_missile": "cross" }` |
| Coulé | `200 OK` | `{ "result": "sunk", "ship": "Destroyer", "bonus_missile": null }` |
| Case déjà jouée | `409 Conflict` | `{ "error": "Cell already played" }` |
| Hors limites | `400 Bad Request` | `{ "error": "Out of bounds" }` |
| Pas votre tour | `403 Forbidden` | `{ "error": "Not your turn" }` |

---

### `GET /games/{game_id}/board` — Consulter le plateau

**Requête**
- Méthode : `GET`
- En-têtes : `Authorization: Bearer <token>`
- Paramètre d'URL : `game_id`
- Query param (optionnel) : `?player=self` ou `?player=opponent`

**Réponse**

| Cas | Status | Corps |
|-----|--------|-------|
| Succès | `200 OK` | `{ "grid": [ [ "empty", "miss", "hit", ... ], ... ] }` |

> Valeurs possibles d'une cellule : `empty`, `miss`, `hit`, `sunk`

---

### `GET /games/{game_id}/status` — État de la partie / Fin de partie

**Requête**
- Méthode : `GET`
- En-têtes : `Authorization: Bearer <token>`
- Paramètre d'URL : `game_id`

**Réponse**

| Cas | Status | Corps |
|-----|--------|-------|
| En cours | `200 OK` | `{ "status": "ongoing", "current_turn": "player1" }` |
| Terminée | `200 OK` | `{ "status": "finished", "winner": "player2" }` |

---

### `POST /games/{game_id}/restart` — Nouvelle partie

**Requête**
- Méthode : `POST`
- En-têtes : `Authorization: Bearer <token>`
- Paramètre d'URL : `game_id`

**Réponse**

| Cas | Status | Corps |
|-----|--------|-------|
| Succès | `201 Created` | `{ "new_game_id": "xyz789", "status": "waiting" }` |
| Partie non terminée | `400 Bad Request` | `{ "error": "Current game is not finished" }` |

---

## Récapitulatif des endpoints

| Méthode | URL | Action |
|---------|-----|--------|
| `POST` | `/auth/login` | Connexion |
| `POST` | `/auth/logout` | Déconnexion |
| `GET` | `/users` | Liste des utilisateurs |
| `GET` | `/users/{id}` | Détail d'un utilisateur |
| `GET` | `/ships` | Liste des types de bateaux |
| `GET` | `/ships/{id}` | Détail d'un bateau |
| `POST` | `/games` | Créer une partie |
| `POST` | `/games/{id}/join` | Rejoindre une partie |
| `GET` | `/games/{id}/ships` | Bateaux de la partie |
| `POST` | `/games/{id}/ships/{sid}/place` | Placer un bateau |
| `PATCH` | `/games/{id}/ships/{sid}/move` | Déplacer un bateau |
| `GET` | `/games/{id}/ready` | Vérifier si tout est placé |
| `POST` | `/games/{id}/start` | Démarrer la partie |
| `POST` | `/games/{id}/fire` | Tirer une torpille |
| `GET` | `/games/{id}/board` | Consulter le plateau |
| `GET` | `/games/{id}/status` | État / fin de partie |
| `POST` | `/games/{id}/restart` | Nouvelle partie |

---

## Liste des fonctionnalités (idées)

- Différents types de missiles ? (missile normal, missile coup double (2 tires), missile zone de dégât (1 cases --> 5 cases en croix X), en colonne  de 3 |, en ligne de 3 _ etc.)
- Connexion au serveur (avec identification des joueurs ? genre un id ou autres)
- Choix de la taille de la grille
- Choix du nombre de bateau
- A chaque tire, on à une petite probabilité d'obtenir un missile (genre une sorte de loto, imaginons que l'on tire un missile puis on touche aucun bateau, il y aura 1 chance sur 100 par exemple de drop un missile spécial (décrit au dessus))
- Ajout d'un radar ? (faudrais voir si c'est pas trop cheat) --> Découvre une zone de 5 cases en croix (X)

 