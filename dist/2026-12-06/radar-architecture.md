# Radar architecture — 6 décembre 2026
<!-- watchtower:2 -->
> **Tokens utilisés :** `non disponible` — compteur runtime non exposé.

Exposition locale commune : à qualifier. Couverture incomplète : AWS/releases_features, AWS/lifecycle_deprecations, AWS/availability_quotas_costs — aws-bedrock-history : lacune 2026-09-07/2026-11-05 ; GCP/security, IA/security — gcp-security-bulletins : lacune 2026-09-12/2026-11-05 ; GCP/lifecycle_deprecations — gcp-deprecation-policy : lacune 2026-09-12/2026-11-05 ; IA/releases_features, IA/availability_quotas_costs — aws-bedrock-history : lacune 2026-09-07/2026-11-05 ; openai-api-changelog : lacune 2026-09-12/2026-11-05 ; anthropic-release-notes : lacune 2026-09-12/2026-11-05 ; IA/lifecycle_deprecations — aws-bedrock-history : lacune 2026-09-07/2026-11-05 ; openai-api-deprecations : lacune 2026-09-12/2026-11-05 ; anthropic-release-notes : lacune 2026-09-12/2026-11-05. Aucune absence de changement n’en est déduite.

## Vue d’ensemble

| Outil | Type | Pitch rapide | Lien vers la section |
|---|---|---|---|
| [Istio ISTIO-SECURITY-2026-009 — contournements mTLS/autorisation en mode ambient et DoS d’istiod](https://istio.io/latest/news/security/istio-security-2026-009/) | plateforme · Istio / Google Cloud | Huit failles Istio, corrigées en 1.31.4 et 1.30.8, peuvent annuler le mTLS STRICT, des AuthorizationPolicy et l’interception sidecar, ou mettre istiod en crash loop. | [Fiche](#istio-istio-security-2026-009--contournements-mtlsautorisation-en-mode-ambient-et-dos-distiod) |
| [Amazon Bedrock — Private Safety Processing pour les modèles OpenAI (Preview)](https://docs.aws.amazon.com/bedrock/latest/userguide/doc-history.html) | service · AWS | Bedrock permet de garder dans son propre bucket S3, chiffré par sa clé KMS, les échanges avec les modèles OpenAI retenus pour la revue de sécurité. | [Fiche](#amazon-bedrock--private-safety-processing-pour-les-modèles-openai-preview) |
| [XERJ](https://github.com/xerj-org/xerj) | outil · Nouveau projet OSS | Un binaire Rust unique qui sert la recherche plein texte, vectorielle et hybride et la mémoire d’agent, avec une API compatible Elasticsearch et un serveur MCP. | [Fiche](#xerj) |
| [OpenAI Admin API — paramètres d’organisation gérables par API, CLI et Terraform](https://developers.openai.com/api/docs/changelog) | service · OpenAI | Les niveaux de service autorisés et la création de clés d’API d’une organisation OpenAI se pilotent par API, CLI ou provider Terraform. | [Fiche](#openai-admin-api--paramètres-dorganisation-gérables-par-api-cli-et-terraform) |
| [GoModel](https://github.com/ENTERPILOT/GoModel) | outil · Nouveau projet OSS | Passerelle d’inférence en Go, sous licence MIT, qui place budgets, limites de débit, cache et garde-fous devant OpenAI, Anthropic et Gemini. | [Fiche](#gomodel) |
| [QM](https://github.com/yc-software/qm) | plateforme · Nouveau projet OSS | Harnais d’agents pour équipes, auto-hébergé, où chaque personne et chaque salon a sa mémoire, ses permissions et sa sandbox durable. | [Fiche](#qm) |
| [open-daytona](https://github.com/andylizf/open-daytona) | outil · Nouveau projet OSS | Sandboxes d’agents isolées par gVisor sans root ni Docker, servies depuis des jobs Slurm derrière l’API du SDK Daytona. | [Fiche](#open-daytona) |

## [Istio ISTIO-SECURITY-2026-009 — contournements mTLS/autorisation en mode ambient et DoS d’istiod](https://istio.io/latest/news/security/istio-security-2026-009/)

- **Pitch rapide :** **Fait :** L’avis ISTIO-SECURITY-2026-009 du 06/11/2026, repris par le bulletin de sécurité Google Cloud mis à jour le 12/11/2026 pour Cloud Service Mesh, corrige dans Istio 1.31.4 et 1.30.8 une PeerAuthentication STRICT ignorée en mode ambient (CVSS 8,2), une AuthorizationPolicy contournable par un Host de casse différente, un contournement du sidecar par entrée conntrack périmée, des crash loops d’istiod et de ztunnel déclenchables depuis le maillage et la réception des secrets d’un autre cluster en multicluster. **Analyse :** Le défaut le plus grave touche le mode ambient, où une politique STRICT au niveau du port était ignorée ; un maillage peut donc avoir accepté du trafic en clair alors que sa configuration affichait le contraire. Inférence : un audit des politiques ne suffit pas à prouver le chiffrement effectif sur les versions affectées.
- **Utilité :** Pour un cluster Kubernetes qui utilise Istio ou Cloud Service Mesh, le correctif rétablit des garanties d’isolement réseau sur lesquelles reposent souvent les règles de sécurité entre services. Limites : le bulletin Google renvoie au bulletin Cloud Service Mesh pour les versions managées, et l’exploitation active n’est pas documentée. Restent à qualifier : présence d’Istio ou de Cloud Service Mesh, version, mode sidecar ou ambient, et usage du multicluster. Niveau : normal ; exposition locale : exposition inconnue (présence et version d’Istio ou de Cloud Service Mesh non inventoriées). **Décision :** qualification par `plateforme Kubernetes`, réexamen le 20/12/2026 ; succès = Chaque maillage Istio ou Cloud Service Mesh inventorié tourne en 1.31.4, 1.30.8 ou plus, ou son absence est confirmée, avant le 20/12/2026.
- **Repères de comparaison :** Cloud Service Mesh managé (correctifs portés par Google) ; Linkerd ; Cilium Service Mesh

### Pitch détaillé

Le même avis touche le plan de contrôle et le plan de données : toute charge disposant d’une identité du maillage peut faire tomber istiod par une requête xDS de debug, et une AuthorizationPolicy vide en mode ambient bloque istiod jusqu’à son retrait. La mise à niveau corrige aussi la fuite de secrets `kubernetes://` entre clusters d’un déploiement multicluster, ce qui justifie de vérifier l’usage du CLUSTER_ID dans ces installations.

## [Amazon Bedrock — Private Safety Processing pour les modèles OpenAI (Preview)](https://docs.aws.amazon.com/bedrock/latest/userguide/doc-history.html)

- **Pitch rapide :** **Fait :** Le 01/12/2026, l’historique documentaire d’Amazon Bedrock a ajouté Private Safety Processing pour les modèles OpenAI, programme d’accès de confiance en Preview publique qui conserve les entrées et sorties retenues pour la revue automatisée de sécurité dans un bucket S3 du client chiffré par sa clé KMS, et a précisé que les API à état comme Responses conservent requêtes et réponses lorsque `store` vaut true et que le comportement `store` du mode par défaut s’applique à tous les modèles. **Analyse :** La rétention imposée par un fournisseur de modèle devient un flux de données que le client stocke et chiffre lui-même, au lieu d’un stockage géré par AWS. La précision sur `store: true` rappelle qu’une API à état conserve les requêtes indépendamment de ce programme.
- **Utilité :** Pour une architecture Bedrock soumise à des exigences de résidence ou de contrôle des clés, ce programme rend la rétention liée à la revue d’abus auditable dans le compte du client. Limites : Preview sur inscription, réservée aux modèles OpenAI listés, sans garantie de disponibilité régionale. Reste à qualifier : usage de Bedrock et des modèles OpenAI, mode de rétention actuel et emploi du paramètre `store`. Niveau : normal ; exposition locale : exposition inconnue (usage de Bedrock et des modèles OpenAI non inventorié). **Décision :** surveillance par `sécurité cloud`, réexamen le 05/01/2027 ; succès = Le mode de rétention Bedrock et le stockage des contenus retenus sont documentés pour chaque compte qui appelle des modèles OpenAI.
- **Repères de comparaison :** Enterprise Data Controls pour les modèles Anthropic sur Bedrock ; zéro rétention (ZDR) ; appel direct de l’API OpenAI

## [XERJ](https://github.com/xerj-org/xerj)

- **Pitch rapide :** **Fait :** Le dépôt xerj-org/xerj (Apache-2.0, environ 25 000 étoiles, créé le 30/06/2026) livre un binaire Rust unique qui indexe code, documents, logs, JSONL/CSV et PDF pour la recherche plein texte BM25, vectorielle et hybride, la mémoire d’agent et le RAG, derrière une API compatible Elasticsearch (`/_search` sur le port 9200) et un serveur MCP ; le modèle Query-1 de la rc.101 n’est disponible que dans les binaires publiés, pas dans le code source. **Analyse :** La compatibilité avec l’API Elasticsearch permet de réutiliser les clients et requêtes existants, ce qui en fait un candidat de stockage RAG léger à côté d’un cluster ELK. Inférence : la partie différenciante, le modèle Query-1, n’est pas open source et casse la compatibilité du format de données avec la version précédente.
- **Utilité :** Pour une équipe déjà outillée en Elasticsearch, XERJ propose un index local pour agents (mémoire, recherche de code et de logs) sans cluster ni embeddings obligatoires. Limites : projet de six mois, versions release candidate, performances mesurées par l’éditeur seul et modèle livré en binaire. Reste à qualifier : couverture réelle de l’API Elasticsearch utilisée par les outils ELK en place. Niveau : normal ; exposition locale : exposition inconnue (aucun déploiement local connu). **Décision :** surveillance par `observabilité`, réexamen le 05/01/2027 ; succès = Au réexamen, la couverture de l’API Elasticsearch et la stabilité du format de données sont documentées par le projet pour une version non release candidate.
- **Repères de comparaison :** Elasticsearch avec recherche vectorielle ; OpenSearch ; Meilisearch

## [OpenAI Admin API — paramètres d’organisation gérables par API, CLI et Terraform](https://developers.openai.com/api/docs/changelog)

- **Pitch rapide :** **Fait :** Le 04/12/2026, OpenAI a ouvert les endpoints `v1/organization`, `v1/organization/service_tier_settings` et `v1/organization/api_key_settings`, qui permettent avec une clé Admin de lire et modifier le profil d’organisation, de choisir les niveaux de service optionnels utilisables par les projets et de contrôler la création de clés d’API personnelles et de comptes de service, via l’Admin API, la CLI OpenAI, les SDK ou le provider Terraform OpenAI. **Analyse :** La politique de clés d’API, souvent configurée à la main dans la console, devient un paramètre versionnable et auditable dans le même dépôt Terraform que le reste de la plateforme.
- **Utilité :** Pour une organisation qui consomme l’API OpenAI, interdire par code les clés personnelles et limiter les niveaux de service réduit les dérives de coût et de sécurité. Limites : nécessite une clé Admin, elle-même à protéger, et la couverture du provider Terraform pour ces endpoints reste à vérifier dans sa documentation. Reste à qualifier : existence d’une organisation OpenAI et gestion actuelle de ses clés. Niveau : normal ; exposition locale : exposition inconnue (organisation OpenAI et gestion Terraform non inventoriées). **Décision :** surveillance par `plateforme IA`, réexamen le 05/01/2027 ; succès = Les paramètres de clés d’API et de niveaux de service d’une organisation OpenAI utilisée sont décrits en Terraform et relus en revue de code.
- **Repères de comparaison :** Provider Terraform anthropics/anthropic ; politiques IAM Bedrock et Vertex AI

## [GoModel](https://github.com/ENTERPILOT/GoModel)

- **Pitch rapide :** **Fait :** Le dépôt ENTERPILOT/GoModel (MIT, environ 1 450 étoiles, lancé sur Show HN le 01/12/2026) fournit une passerelle d’inférence en Go qui accepte les formats OpenAI (`/v1`), Anthropic (`/v1/messages`) et Gemini (beta), avec budgets et limites par utilisateur, équipe ou clé, cache exact et sémantique, garde-fous en requête et réponse, plugins de routage, journal de requêtes et métriques Prometheus, déployable en conteneur Docker. **Analyse :** GoModel regroupe dans un binaire les fonctions habituellement réparties entre passerelle d’API, gestion des clés et observabilité des coûts, avec des API compatibles qui laissent les SDK officiels inchangés.
- **Utilité :** Pour une plateforme qui expose plusieurs fournisseurs de modèles à des équipes, GoModel offre un point unique de contrôle des coûts, des quotas et des politiques, déployable en conteneur. Limites : projet porté par un seul éditeur, support Gemini en beta, benchmarks non reproduits. Reste à qualifier : besoin réel d’une passerelle multi-fournisseurs et exigences de haute disponibilité. Niveau : normal ; exposition locale : exposition inconnue (aucune passerelle d’inférence inventoriée). **Décision :** surveillance par `plateforme IA`, réexamen le 05/01/2027 ; succès = Au réexamen, une décision écrite indique si une passerelle d’inférence multi-fournisseurs est nécessaire, et lesquelles de GoModel, LiteLLM ou agentgateway sont retenues pour comparaison.
- **Repères de comparaison :** LiteLLM ; agentgateway ; Envoy AI Gateway

## [QM](https://github.com/yc-software/qm)

- **Pitch rapide :** **Fait :** Le dépôt yc-software/qm (MIT, environ 16 400 étoiles, créé le 29/07/2026) fournit un harnais d’agents pour équipes, utilisable dans Slack et sur le web et déployé dans son propre cloud (`qm init --target aws|render|fly`), où chaque personne et chaque salon dispose de sa mémoire, de ses fichiers, de sa vue du trousseau, de ses permissions, de ses tâches planifiées et d’une sandbox durable, avec une configuration d’organisation qui fixe les modèles autorisés et la politique de partage. **Analyse :** QM traite l’agent d’équipe comme un service multi-locataire, avec isolation par périmètre et politique d’organisation, plutôt que comme un assistant personnel partagé.
- **Utilité :** Pour une organisation qui veut des agents toujours actifs sans confier données et clés à un service hébergé, QM fournit un modèle de déploiement dans son propre cloud, AWS compris. Limites : intégration centrée sur Slack, sandboxes et secrets à durcir selon le guide du fournisseur choisi, maturité d’exploitation non documentée. Reste à qualifier : besoin d’un agent partagé et contraintes d’hébergement des données. Niveau : normal ; exposition locale : exposition inconnue (aucun agent d’équipe déployé connu). **Décision :** surveillance par `plateforme IA`, réexamen le 05/01/2027 ; succès = Au réexamen, le modèle d’isolation (sandbox, secrets, permissions) est documenté pour la cible AWS et comparé à une offre managée.
- **Repères de comparaison :** Claude Managed Agents auto-hébergé ; OpenHands ; agents hébergés des éditeurs

## [open-daytona](https://github.com/andylizf/open-daytona)

- **Pitch rapide :** **Fait :** Le dépôt andylizf/open-daytona (Apache-2.0, créé le 29/11/2026) exécute des sandboxes Linux isolées par gVisor lancé en espace de noms utilisateur, sans root, Docker, plage subuid ni cgroup délégué, dans des jobs Slurm ordinaires derrière une passerelle HTTP qui parle l’API du SDK Python Daytona non modifié (versions 0.x et 2.x), avec limites mémoire et disque et pile réseau propres à chaque sandbox. **Analyse :** Inférence : le schéma « gVisor dans un espace de noms utilisateur + API de sandbox compatible » est transposable hors Slurm, par exemple pour exécuter du code d’agent sur des nœuds sans privilège.
- **Utilité :** Pour qui exécute du code produit par des agents, le projet montre qu’une isolation forte est possible sans droits d’administration sur les nœuds et sans changer de SDK client. Limites : projet d’une semaine, conçu pour l’apprentissage par renforcement sur Slurm, mesures publiées par l’auteur seul. Reste à qualifier : besoin de sandboxes d’agents auto-hébergées. Niveau : signal faible ; exposition locale : exposition inconnue (pas de cluster Slurm ni de sandbox d’agents inventoriés). **Décision :** surveillance par `plateforme IA`, réexamen le 05/01/2027 ; succès = Au réexamen, le projet est toujours maintenu et documente un mode de déploiement hors Slurm, ou il est retiré de la veille.

## Sujets écartés

- [superpowers](https://github.com/obra/superpowers) — impact architectural non démontré : Outil de méthode pour le poste du développeur ; aucune conséquence identifiable sur une architecture de plateforme ou son exploitation.
- [magnitude](https://github.com/magnitudedev/magnitude) — impact architectural non démontré : Cible le poste de travail (Mac et PC) ; pas d’effet sur l’inférence en cloud ou sur Kubernetes.
- [BetterDB monitor](https://github.com/BetterDB-inc/monitor) — preuve primaire absente : Licence non déclarée par l’API GitHub (NOASSERTION) : statut open source non vérifié.
- [dex (Durable Execution)](https://github.com/superdurable/dex) — changement non substantiel : Licence non déclarée par l’API GitHub (NOASSERTION) et dépôt existant depuis 2023 : ni licence ni nouveauté vérifiées.
- [basinkv](https://github.com/zellige-ai/basinkv) — preuve primaire absente : Aucune licence déclarée : statut open source non vérifié.
- [OpenAI — Health alerts](https://developers.openai.com/api/docs/changelog) — impact architectural non démontré : Fonction de console sans changement de contrat d’intégration ni d’exploitation documenté au-delà de la notification.
- [Claude Enterprise — contrôle des fichiers par Inference hooks (beta)](https://platform.claude.com/docs/en/release-notes/overview) — impact architectural non démontré : Concerne l’application claude.ai d’entreprise, pas une architecture déployée ; aucun effet sur la stack déclarée.
- Rendement : 7 fiches compactes et 7 rejets notables. Les flux fournisseurs n’ont aucun élément entre le radar du 05/12 et le 06/12 (curseurs avancés hier) ; les pages AWS Bedrock, bulletins GCP, OpenAI et Anthropic (fenêtre 06/11–06/12) ont surtout livré des sujets déjà traités les 27/11 et 05/12 et ne laissent que trois nouveautés fournisseurs (Istio via le bulletin GCP, Private Safety Processing Bedrock, Admin API OpenAI). La découverte open source, élargie à six flux, a extrait 108 dépôts : la plupart sont hors périmètre (skills de design, jeux, médias), promotionnels ou sans licence ; quatre nouveaux projets franchissent les trois filtres après lecture du README (XERJ, GoModel, QM, open-daytona). cncf-maturity n’a aucun changement de maturité CNCF dans les trente derniers jours.

## Sources consultées

- `gcp-security-bulletins` — contrôle — [Istio ISTIO-SECURITY-2026-009 — contournements mTLS/autorisation en mode ambient et DoS d’istiod](https://istio.io/latest/news/security/istio-security-2026-009/) — Istio 1.31.0 à 1.31.3 et 1.30.0 à 1.30.7 ; Cloud Service Mesh (bulletin GCP du 12/11/2026) ; publié le 2026-11-06 ; effet 2026-11-06 ; consulté le 2026-12-06 ; Avis lu : versions affectées 1.31.0–1.31.3 et 1.30.0–1.30.7, correctifs 1.31.4 et 1.30.8, huit GHSA dont GHSA-rr2c-p22p-6r9r (8,2).
- `aws-bedrock-history` — contrôle — [Amazon Bedrock — Private Safety Processing pour les modèles OpenAI (Preview)](https://docs.aws.amazon.com/bedrock/latest/userguide/doc-history.html) — Private Safety Processing (programme d’accès de confiance, Preview publique, 01/12/2026) ; publié le 2026-12-01 ; effet 2026-12-01 ; consulté le 2026-12-06 ; Entrées du 01/12/2026 : nouvelle page Private Safety Processing (preview) et mise à jour Data retention (ZDR, store, actions IAM).
- `trendshift` — découverte — [XERJ](https://github.com/xerj-org/xerj) — rc.101 (dépôt actif le 06/12/2026) ; publié le 2026-12-06 ; effet inconnue ; consulté le 2026-12-06 ; README lu : licence Apache-2.0, API Elasticsearch, serveur MCP, modèle Query-1 hors code public, format de données 4 non rétrocompatible avec rc.100.
- `openai-api-changelog` — contrôle — [OpenAI Admin API — paramètres d’organisation gérables par API, CLI et Terraform](https://developers.openai.com/api/docs/changelog) — v1/organization, v1/organization/service_tier_settings, v1/organization/api_key_settings (04/12/2026) ; publié le 2026-12-04 ; effet 2026-12-04 ; consulté le 2026-12-06 ; Changelog, entrée du 04/12/2026 : trois endpoints d’organisation, Admin API, CLI, SDK et provider Terraform.
- `hn-show` — découverte — [GoModel](https://github.com/ENTERPILOT/GoModel) — branche principale active le 06/12/2026 ; publié le 2026-12-01 ; effet inconnue ; consulté le 2026-12-06 ; README lu : licence MIT, trois formats d’API, budgets, rate limits, cache, guardrails, plugins, Prometheus, image Docker.
- `github-trending` — découverte — [QM](https://github.com/yc-software/qm) — branche principale active le 06/12/2026 ; publié le 2026-12-06 ; effet inconnue ; consulté le 2026-12-06 ; README lu : licence MIT, périmètres isolés, sandbox par périmètre, Postgres, cibles AWS/Render/Fly, contrôle d’administration.
- `github-new-ai` — découverte — [open-daytona](https://github.com/andylizf/open-daytona) — dépôt créé le 29/11/2026 ; publié le 2026-12-03 ; effet inconnue ; consulté le 2026-12-06 ; README lu : licence Apache-2.0, gVisor sans privilège, pool de jobs Slurm, compatibilité SDK Daytona 0.x/2.x, mesures de l’auteur.
- `aws-whats-new`, `aws-security-bulletins`, `aws-eks-lifecycle`, `gcp-release-notes`, `gke-release-notes`, `vertex-ai-release-notes`, `gke-security-bulletins`, `gcp-deprecation-policy`, `anthropic-release-notes`, `openai-api-deprecations` — contrôle — deltas lus dans le cache local le 2026-12-06 via le digest ; candidats retenus ou écartés listés ci-dessus.
- `github-trending` et `trendshift` et `github-new-ai` et `github-new-cloud` et `hn-show` et `cncf-maturity` — découverte — consultés le 2026-12-06.

```watchtower-couverture
algorithm: scan-filter-verify-publish
control_sources:
- aws-whats-new
- aws-bedrock-history
- aws-security-bulletins
- aws-eks-lifecycle
- gcp-release-notes
- gke-release-notes
- vertex-ai-release-notes
- gcp-security-bulletins
- gke-security-bulletins
- gcp-deprecation-policy
- openai-api-changelog
- anthropic-release-notes
- openai-api-deprecations
discovery_sources:
- github-trending
- trendshift
- github-new-ai
- github-new-cloud
- hn-show
- cncf-maturity
qualification_sources:
- github-repository-metadata
coverage:
- domain: AWS
  lane: releases_features
  sources:
  - aws-whats-new
  - aws-bedrock-history
  scope: Annonces AWS générales et historique Bedrock ; disponibilité fournisseur, pas exposition locale.
  checked_at: '2026-12-06T18:31:56+01:00'
  from: '2026-11-06'
  through: '2026-12-06'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-11-05'
- domain: AWS
  lane: security
  sources:
  - aws-security-bulletins
  scope: Bulletins de sécurité AWS (services, SDK, agents, EKS) ; exposition locale inconnue.
  checked_at: '2026-12-06T18:31:56+01:00'
  from: '2026-12-05'
  through: '2026-12-06'
  result: aucun changement retenu
  complete: true
  note: Delta 2026-12-05/2026-12-06 collecté par script ; lecture ciblée via le digest.
- domain: AWS
  lane: lifecycle_deprecations
  sources:
  - aws-eks-lifecycle
  - aws-bedrock-history
  scope: Historique documentaire EKS et Bedrock ; inventaire local des versions inconnu.
  checked_at: '2026-12-06T18:31:56+01:00'
  from: '2026-11-06'
  through: '2026-12-06'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-11-05'
- domain: AWS
  lane: availability_quotas_costs
  sources:
  - aws-whats-new
  - aws-bedrock-history
  scope: Régions, quotas et coûts AWS/Bedrock annoncés ; pas d’exposition locale.
  checked_at: '2026-12-06T18:31:56+01:00'
  from: '2026-11-06'
  through: '2026-12-06'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-11-05'
- domain: GCP
  lane: releases_features
  sources:
  - gcp-release-notes
  - gke-release-notes
  - vertex-ai-release-notes
  scope: Notes de version Google Cloud agrégées, GKE et Vertex AI ; disponibilité fournisseur, pas exposition locale.
  checked_at: '2026-12-06T18:31:56+01:00'
  from: '2026-12-05'
  through: '2026-12-06'
  result: aucun changement retenu
  complete: true
  note: Delta 2026-12-05/2026-12-06 collecté par script ; lecture ciblée via le digest.
- domain: GCP
  lane: security
  sources:
  - gcp-security-bulletins
  - gke-security-bulletins
  scope: Bulletins de sécurité Google Cloud et GKE ; versions locales inconnues.
  checked_at: '2026-12-06T18:31:56+01:00'
  from: '2026-11-06'
  through: '2026-12-06'
  result: aucun changement retenu
  complete: false
  note: 'gcp-security-bulletins : lacune 2026-09-12/2026-11-05'
- domain: GCP
  lane: lifecycle_deprecations
  sources:
  - gcp-deprecation-policy
  - gke-release-notes
  - vertex-ai-release-notes
  scope: Politique de dépréciation, changements de comportement GKE/Vertex AI et sections Breaking/Deprecated GCP.
  checked_at: '2026-12-06T18:31:56+01:00'
  from: '2026-11-06'
  through: '2026-12-06'
  result: aucun changement retenu
  complete: false
  note: 'gcp-deprecation-policy : lacune 2026-09-12/2026-11-05'
- domain: GCP
  lane: availability_quotas_costs
  sources:
  - gcp-release-notes
  - vertex-ai-release-notes
  scope: Disponibilités régionales, machines et modèles GCP/Vertex AI ; pas d’exposition locale.
  checked_at: '2026-12-06T18:31:56+01:00'
  from: '2026-12-05'
  through: '2026-12-06'
  result: aucun changement retenu
  complete: true
  note: Delta 2026-12-05/2026-12-06 collecté par script ; lecture ciblée via le digest.
- domain: IA
  lane: releases_features
  sources:
  - aws-bedrock-history
  - vertex-ai-release-notes
  - openai-api-changelog
  - anthropic-release-notes
  scope: Changelogs OpenAI, Anthropic, Bedrock et Vertex AI ; disponibilité fournisseur, usage local inconnu.
  checked_at: '2026-12-06T18:31:56+01:00'
  from: '2026-11-06'
  through: '2026-12-06'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-11-05 ; openai-api-changelog : lacune 2026-09-12/2026-11-05 ; anthropic-release-notes : lacune 2026-09-12/2026-11-05'
- domain: IA
  lane: security
  sources:
  - aws-security-bulletins
  - gcp-security-bulletins
  scope: Bulletins AWS et GCP touchant SDK, serveurs MCP et agents ; exposition locale inconnue.
  checked_at: '2026-12-06T18:31:56+01:00'
  from: '2026-11-06'
  through: '2026-12-06'
  result: aucun changement retenu
  complete: false
  note: 'gcp-security-bulletins : lacune 2026-09-12/2026-11-05'
- domain: IA
  lane: lifecycle_deprecations
  sources:
  - aws-bedrock-history
  - vertex-ai-release-notes
  - openai-api-deprecations
  - anthropic-release-notes
  scope: Dépréciations de modèles et de versions d’API OpenAI, Anthropic, Bedrock et Vertex AI.
  checked_at: '2026-12-06T18:31:56+01:00'
  from: '2026-11-06'
  through: '2026-12-06'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-11-05 ; openai-api-deprecations : lacune 2026-09-12/2026-11-05 ; anthropic-release-notes : lacune 2026-09-12/2026-11-05'
- domain: IA
  lane: availability_quotas_costs
  sources:
  - aws-bedrock-history
  - vertex-ai-release-notes
  - openai-api-changelog
  - anthropic-release-notes
  scope: Canaux d’accès, régions, quotas et coûts des API IA.
  checked_at: '2026-12-06T18:31:56+01:00'
  from: '2026-11-06'
  through: '2026-12-06'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-11-05 ; openai-api-changelog : lacune 2026-09-12/2026-11-05 ; anthropic-release-notes : lacune 2026-09-12/2026-11-05'
```

## Sources en échec

- `aws-bedrock-history` — `2026-09-07/2026-11-05` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `gcp-security-bulletins` — `2026-09-12/2026-11-05` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `gcp-deprecation-policy` — `2026-09-12/2026-11-05` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `openai-api-changelog` — `2026-09-12/2026-11-05` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `openai-api-deprecations` — `2026-09-12/2026-11-05` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `anthropic-release-notes` — `2026-09-12/2026-11-05` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
