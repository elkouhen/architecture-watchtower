# Radar architecture — 5 décembre 2026
<!-- watchtower:2 -->
> **Tokens utilisés :** `non disponible` — compteur runtime non exposé.

Exposition locale commune : à qualifier. Couverture incomplète : AWS/releases_features, AWS/availability_quotas_costs — aws-whats-new : flux plafonné, période 2026-11-27/2026-11-28 non couverte ; aws-bedrock-history : lacune 2026-09-07/2026-11-04 ; AWS/lifecycle_deprecations — aws-bedrock-history : lacune 2026-09-07/2026-11-04 ; GCP/security, IA/security — gcp-security-bulletins : lacune 2026-09-12/2026-11-04 ; GCP/lifecycle_deprecations — gcp-deprecation-policy : lacune 2026-09-12/2026-11-04 ; IA/releases_features, IA/availability_quotas_costs — aws-bedrock-history : lacune 2026-09-07/2026-11-04 ; openai-api-changelog : lacune 2026-09-12/2026-11-04 ; anthropic-release-notes : lacune 2026-09-12/2026-11-04 ; IA/lifecycle_deprecations — aws-bedrock-history : lacune 2026-09-07/2026-11-04 ; openai-api-deprecations : lacune 2026-09-12/2026-11-04 ; anthropic-release-notes : lacune 2026-09-12/2026-11-04. Aucune absence de changement n’en est déduite.

## Vue d’ensemble

| Outil | Type | Pitch rapide | Lien vers la section |
|---|---|---|---|
| [AWS IAM et EKS Pod Identity — identité d’agent et de workload SPIFFE (Preview)](https://aws.amazon.com/about-aws/whats-new/2026/12/aws-iam-agent-workload-identity/) | service · AWS | AWS donne à chaque pod EKS et à chaque agent une identité SPIFFE vérifiable, distincte de son rôle IAM, avec JWT et X.509 courts renouvelés automatiquement. | [Fiche](#aws-iam-et-eks-pod-identity--identité-dagent-et-de-workload-spiffe-preview) |
| [Language Servers for AWS — cinq CVE (consentement MCP, exécution de commande, limites d’espace de travail)](https://aws.amazon.com/security/security-bulletins/rss/2026-206-aws/) | outil · AWS | Le runtime des plugins IDE Amazon Q Developer laissait contourner le consentement aux serveurs MCP et sortir de l’espace de travail : cinq CVE corrigées en 1.81.0, sans contournement. | [Fiche](#language-servers-for-aws--cinq-cve-consentement-mcp-exécution-de-commande-limites-despace-de-travail) |
| [Claude Sonnet 4.5 — retrait sur la Claude API](https://platform.claude.com/docs/en/release-notes/overview) | modèle · Anthropic | Claude Sonnet 4.5 est retiré de la Claude API depuis le 30/11/2026 ; toute intégration épinglée sur cet identifiant échoue. | [Fiche](#claude-sonnet-45--retrait-sur-la-claude-api) |
| [Serveur MCP distant Resource Manager — outils de lecture et d’écriture des politiques IAM (Preview)](https://docs.cloud.google.com/release-notes#December_02_2026) | service · GCP | Google permet aux agents IA de lire et de modifier les politiques IAM jusqu’au niveau organisation via le serveur MCP managé de Resource Manager, en Preview. | [Fiche](#serveur-mcp-distant-resource-manager--outils-de-lecture-et-décriture-des-politiques-iam-preview) |
| [AWS Continuum for software supply chain — blocage des paquets et serveurs MCP malveillants (Preview)](https://aws.amazon.com/about-aws/whats-new/2026/12/continuum-software-supply-chain-preview/) | service · AWS | AWS ouvre en Preview un contrôle avant installation qui bloque paquets open source et serveurs MCP malveillants sur postes, pipelines CI et agents de code. | [Fiche](#aws-continuum-for-software-supply-chain--blocage-des-paquets-et-serveurs-mcp-malveillants-preview) |
| [Infisical](https://github.com/Infisical/infisical) | plateforme · Nouveau projet OSS | Infisical, plateforme open source de secrets, PKI et accès privilégié, ajoute un Agent Vault qui injecte les identifiants à la frontière réseau et un serveur MCP administrable. | [Fiche](#infisical) |
| [mcpfs](https://github.com/openai/mcpfs) | outil · Nouveau projet OSS | OpenAI publie mcpfs, une démonstration qui monte des serveurs MCP comme système de fichiers en lecture seule, outils compris sous forme de scripts Bash. | [Fiche](#mcpfs) |

## [AWS IAM et EKS Pod Identity — identité d’agent et de workload SPIFFE (Preview)](https://aws.amazon.com/about-aws/whats-new/2026/12/aws-iam-agent-workload-identity/)

- **Pitch rapide :** **Fait :** Le 01/12/2026, AWS a lancé en Preview l’identité d’agent et de workload d’IAM, conforme SPIFFE, émise seulement après attestation du workload par le service qui l’exécute (EKS Pod Identity, AgentCore Runtime ou Gateway), avec des JWT et certificats X.509 de courte durée renouvelés automatiquement, référençables dans les politiques IAM et CloudTrail, sans surcoût sur EKS. **Analyse :** Jusqu’ici, l’identité d’un pod sur AWS se confondait avec le rôle IAM qu’il assume ; séparer identité et permissions permet d’auditer et d’autoriser un workload précis même lorsque plusieurs partagent un rôle. Inférence : les SVID X.509 émis par AWS peuvent couvrir le mTLS entre services et l’accès aux API tierces sans secret stocké, ce qui recoupe le périmètre de SPIRE, d’un service mesh ou d’une PKI Vault.
- **Utilité :** Pour une plateforme EKS, c’est la première brique managée qui relie attestation du pod, identité de workload standard et politiques IAM, sans surcoût. Limites : Preview, comportement de renouvellement, interopérabilité avec les trust domains SPIFFE existants et support hors EKS/AgentCore à vérifier ; un contrôle de production critique ne doit pas reposer seul sur cette Preview. Restent à qualifier : usage actuel de Pod Identity ou d’IRSA, présence de SPIRE, d’Istio ou de Vault PKI pour le mTLS, et besoins d’authentification vers des API tierces. Niveau : normal ; exposition locale : exposition inconnue (usage d’EKS Pod Identity, d’IRSA ou de SPIRE non inventorié). **Décision :** qualification par `plateforme Kubernetes et sécurité IAM`, réexamen le 19/12/2026 ; succès = Mode d’identité des pods (Pod Identity, IRSA, SPIRE, mesh) recensé par cluster EKS et décision documentée (essai hors production, attente de GA ou rejet) avec le composant mTLS qu’elle remplacerait éventuellement, au 19/12/2026.
- **Repères de comparaison :** SPIRE auto-géré ; EKS Pod Identity et IRSA sans identité de workload ; PKI Vault ou certificats du service mesh

### Pitch détaillé

Conséquence transverse : la même semaine, IAM Credential Broker et AgentCore Gateway s’appuient sur cette identité pour délivrer des identifiants externes aux agents ; l’identité de workload devient le pivot commun aux pods applicatifs et aux agents IA.

## [Language Servers for AWS — cinq CVE (consentement MCP, exécution de commande, limites d’espace de travail)](https://aws.amazon.com/security/security-bulletins/rss/2026-206-aws/)

- **Pitch rapide :** **Fait :** Le bulletin 2026-206-AWS (01/12/2026) décrit cinq CVE (CVE-2026-137931 à 137935) dans Language Servers for AWS, le runtime des plugins IDE Amazon Q Developer — deux sur la vérification du consentement aux serveurs MCP, une sur l’outil de revue de code, deux sur les contrôles de limite d’espace de travail via liens symboliques — toutes corrigées en 1.81.0 (npm @aws/lsp-codewhisperer 0.0.130), sans contournement ; les installations sans réseau ou à runtime épinglé peuvent ne pas se mettre à jour seules. **Analyse :** Le consentement à l’ajout d’un serveur MCP est le seul garde-fou entre un dépôt piégé et l’exécution de commandes avec les identifiants cloud du développeur ; son contournement transforme l’assistant de code en vecteur d’exécution. Inférence : la mise à jour automatique ne couvre pas les postes hors ligne ou épinglés, donc la vérification doit passer par l’inventaire des postes plutôt que par la confiance dans l’auto-update.
- **Utilité :** Le correctif est simple (version 1.81.0 / npm 0.0.130 et redémarrage de l’IDE), mais ces runtimes sont téléchargés par les plugins et échappent souvent à la gestion de parc. Le risque concret porte sur les postes qui ouvrent des dépôts non fiables avec des profils AWS actifs. Restent à qualifier : postes utilisant Amazon Q Developer, version du runtime, présence d’installations hors ligne ou épinglées et identifiants accessibles depuis l’IDE. Niveau : normal ; exposition locale : exposition inconnue (usage des plugins Amazon Q Developer sur les postes non inventorié). **Décision :** qualification par `sécurité des postes développeurs et outillage IA`, réexamen le 19/12/2026 ; succès = Postes équipés d’Amazon Q Developer recensés avec la version de Language Servers for AWS ; toutes les installations sont en 1.81.0 ou plus, ou une exception documentée existe, au 19/12/2026.
- **Repères de comparaison :** Mise à jour forcée par gestion de parc ; Profils AWS à courte durée via IAM Identity Center ; Liste blanche des serveurs MCP autorisés

## [Claude Sonnet 4.5 — retrait sur la Claude API](https://platform.claude.com/docs/en/release-notes/overview)

- **Pitch rapide :** **Fait :** Le 30/11/2026, Anthropic a retiré Claude Sonnet 4.5 (claude-sonnet-4-5-20250929 et claude-sonnet-4-5) de la Claude API, où toute requête renvoie désormais une erreur ; Anthropic recommande Claude Sonnet 5.5 et renvoie à la page des dépréciations pour les dates propres aux autres plateformes. **Analyse :** Le retrait touche l’identifiant daté et l’alias, donc même les intégrations qui croyaient suivre une version stable échouent. Inférence : les dates distinctes sur Bedrock et Google Cloud peuvent masquer le problème tant qu’une application passe par ces canaux, puis le faire réapparaître plus tard.
- **Utilité :** La migration vers Sonnet 5.5 exige une requalification des prompts, des coûts et des sorties structurées, pas un simple changement d’identifiant. Restent à qualifier : inventaire des identifiants de modèles dans le code, la configuration et les pipelines, canal d’accès utilisé (Claude API, Bedrock, Google Cloud) et dates de retrait propres à chaque canal. Niveau : normal ; exposition locale : exposition inconnue (identifiants de modèles utilisés par les applications et pipelines non inventoriés). **Décision :** qualification par `architecture IA`, réexamen le 19/12/2026 ; succès = Aucun appel à claude-sonnet-4-5 sur la Claude API dans les journaux ou la configuration, et dates de retrait Bedrock et Google Cloud relevées pour les usages restants, au 19/12/2026.
- **Repères de comparaison :** Claude Sonnet 5.5 ; Alias de modèle centralisé dans une passerelle LLM ; Bascule temporaire vers Bedrock ou Google Cloud selon leurs dates

## [Serveur MCP distant Resource Manager — outils de lecture et d’écriture des politiques IAM (Preview)](https://docs.cloud.google.com/release-notes#December_02_2026)

- **Pitch rapide :** **Fait :** Le 02/12/2026, Google a mis en Preview les outils get_*_iam_policy et set_*_iam_policy et les endpoints /mcp/projects, /mcp/folders et /mcp/organizations du serveur MCP distant de Resource Manager, qui permettent à des agents IA de lire et de modifier les politiques IAM des projets, dossiers et organisations Google Cloud. **Analyse :** L’outil set_*_iam_policy rend un agent capable d’élever ses propres droits ou ceux d’un tiers si son principal détient setIamPolicy ; la frontière de sécurité n’est plus l’outil MCP mais le rôle accordé au compte de service de l’agent. Inférence : séparer les endpoints par niveau (/mcp/projects, /mcp/folders, /mcp/organizations) facilite une restriction par périmètre, à condition de ne publier aux agents que l’endpoint nécessaire.
- **Utilité :** Utile pour automatiser des revues ou corrections IAM assistées, mais à réserver à des agents sous approbation humaine, avec des principaux dédiés et des journaux d’audit IAM surveillés. La Preview ne doit pas porter un contrôle de production. Restent à qualifier : usage des serveurs MCP Google Cloud par des agents ou assistants, principaux utilisés, présence de rôles comportant setIamPolicy et contraintes d’organisation applicables. Niveau : normal ; exposition locale : exposition inconnue (usage des serveurs MCP Google Cloud par des agents non inventorié). **Décision :** qualification par `sécurité plateforme GCP`, réexamen le 19/12/2026 ; succès = Liste des principaux d’agents ayant accès aux serveurs MCP Google Cloud établie, aucun ne détenant setIamPolicy hors besoin documenté, et règle d’alerte sur les modifications IAM effectuées par ces principaux définie au 19/12/2026.
- **Repères de comparaison :** Terraform avec revue de plan pour les changements IAM ; Policy Intelligence (recommandations IAM) ; Agent sans outil d’écriture IAM

## [AWS Continuum for software supply chain — blocage des paquets et serveurs MCP malveillants (Preview)](https://aws.amazon.com/about-aws/whats-new/2026/12/continuum-software-supply-chain-preview/)

- **Pitch rapide :** **Fait :** Le 01/12/2026, AWS a ouvert en Preview publique le blocage de Continuum for software supply chain, qui vérifie paquets open source et serveurs MCP avant installation sur postes, pipelines et agents de code et bloque ceux identifiés comme malveillants, facturé par évaluation dans trois régions dont Francfort, ainsi que des images d’exécution durcies Python, Node.js, Java et Go en gated preview. **Analyse :** Le service traite le serveur MCP comme un artefact de chaîne d’approvisionnement au même titre qu’un paquet npm ou PyPI, ce qui comble un angle mort des outils SCA classiques. Inférence : son efficacité dépend du point d’insertion (proxy de registre, hook d’installation, intégration à l’agent), que l’annonce ne détaille pas.
- **Utilité :** Pertinent pour des pipelines GitHub Actions et GitLab CI et des agents de code qui installent des dépendances sans revue. Limites : Preview, trois régions dont Francfort, facturation par évaluation, modes d’intégration et taux de faux positifs à documenter ; un contrôle Preview ne doit pas être la seule barrière. Restent à qualifier : proxy ou registre de paquets en place, points d’installation des agents de code et budget par évaluation. Niveau : normal ; exposition locale : exposition inconnue (registres, proxys de paquets et pipelines GitHub Actions/GitLab CI non inventoriés). **Décision :** surveillance par `sécurité de la chaîne d’approvisionnement`, réexamen le 04/01/2027 ; succès = Critère de réexamen au 04/01/2027 — modes d’intégration (proxy, CLI, CI) et tarification documentés, et comparaison écrite avec le proxy de registre ou l’outil SCA en place.
- **Repères de comparaison :** Proxy de registre (Artifactory, Nexus, CodeArtifact) avec politique ; OpenSSF Malicious Packages via outil SCA ; Liste blanche de serveurs MCP

## [Infisical](https://github.com/Infisical/infisical)

- **Pitch rapide :** **Fait :** Le dépôt Infisical/infisical (MIT hors répertoires ee, environ 31 800 étoiles, release v0.167.23 du 04/12/2026, plusieurs releases par jour) fournit une plateforme de secrets, certificats, KMS et accès privilégié déployable par Docker Compose, Helm, opérateur Kubernetes ou CloudFormation, avec un Agent Vault où les agents passent par un proxy qui attache l’identifiant réel à la frontière réseau, et un serveur MCP dont l’accès est activable et révocable par organisation. **Analyse :** L’Agent Vault applique aux agents de code le pattern du proxy d’identifiants : l’agent ne détient jamais le secret, le proxy l’attache à la requête sortante et journalise la session. Inférence : face à Vault, Infisical se positionne sur la simplicité d’exploitation et l’outillage agents, mais le partage MIT/ee impose de vérifier quelles fonctions relèvent de la licence commerciale.
- **Utilité :** Pour une stack qui suit l’écosystème HashiCorp, c’est un repère de comparaison à Vault (secrets, PKI, opérateur Kubernetes, Helm) plutôt qu’une recommandation de migration. Le rythme de plusieurs releases par jour impose une politique de mise à jour stricte en auto-hébergement. Restent à qualifier : fonctions sous licence ee, compatibilité avec les intégrations Vault existantes et besoins d’accès aux secrets pour des agents. Niveau : normal ; exposition locale : aucun déploiement local. **Décision :** surveillance par `sécurité plateforme`, réexamen le 04/01/2027 ; succès = Critère de réexamen au 04/01/2027 — périmètre MIT et ee de l’Agent Vault et de l’opérateur Kubernetes documenté et comparé aux fonctions Vault utilisées.
- **Repères de comparaison :** HashiCorp Vault ; External Secrets Operator avec AWS Secrets Manager ou GCP Secret Manager ; IAM Credential Broker (AWS)

### Pitch détaillé

Conséquence transverse : AWS (IAM Credential Broker, AgentCore Gateway) et Infisical (Agent Vault) convergent la même semaine vers le proxy d’identifiants pour agents ; ce pattern devient un critère de choix des gestionnaires de secrets.

## [mcpfs](https://github.com/openai/mcpfs)

- **Pitch rapide :** **Fait :** Le dépôt openai/mcpfs (Apache-2.0, environ 1 300 étoiles, un seul commit, aucune release) expose des serveurs MCP comme système de fichiers en lecture seule, monté localement via FUSE ou servi à une VM Linux via vhost-user virtio-fs, où ressources et skills sont des fichiers et chaque outil un script Bash généré ; le README le présente comme une démonstration non prête pour la production. **Analyse :** Le projet traduit MCP dans l’interface la plus universelle des agents, le shell et le système de fichiers, ce qui rend les outils MCP utilisables par n’importe quel agent capable de lancer cat, grep ou un script. Inférence : le backend virtio-fs permet de garder les identifiants MCP côté hôte et d’exposer les outils à une VM sandbox, mais tout processus de la VM peut alors agir avec ces identifiants.
- **Utilité :** C’est un signal de conception, pas un composant : un commit, aucune release, Linux uniquement et un avertissement explicite « not production ready ». L’intérêt pour une plateforme est le pattern d’intégration agent-outils par fichiers dans une sandbox VM. Restent à qualifier : évolution du dépôt, adoption du pattern par d’autres harnais et modèle d’autorisation par outil. Niveau : signal faible ; exposition locale : aucun déploiement local. **Décision :** surveillance par `architecture IA`, réexamen le 04/01/2027 ; succès = Critère de réexamen au 04/01/2027 — le dépôt publie une release ou documente un modèle d’autorisation par outil, ou le pattern est repris par un autre harnais d’agents.
- **Repères de comparaison :** Client MCP natif du harnais ; Agent Skills (SKILL.md) avec CLI ; Passerelle MCP (agentgateway)

## Sujets écartés

- Hors capacité après classement déterministe (7 sujets publiés) : [Amazon Bedrock Gateway et smart routing (gated preview)](https://aws.amazon.com/about-aws/whats-new/2026/12/amazon-bedrock-gateway-smart-routing-gated-preview/) ; [Provider Terraform anthropics/anthropic (beta)](https://platform.claude.com/docs/en/release-notes/overview) ; [GKE — réservations de ressources des nœuds tenant compte de la densité de pods](https://docs.cloud.google.com/release-notes#December_02_2026) ; [Amazon CloudWatch profiles — profilage continu OpenTelemetry (Preview)](https://aws.amazon.com/about-aws/whats-new/2026/11/amazon-cloudwatch-profiles-preview/).
- [Gemini Enterprise Agent Platform — SSRF et confused deputy dans le /api-proxy d’Agent Studio](https://docs.cloud.google.com/release-notes#November_30_2026) — impact architectural non démontré : Produit (App Builder d’Agent Studio) hors stack déclarée ; correctif côté fournisseur sans changement de contrat d’architecture pour Kubernetes ou les services suivis.
- [Noyau Linux — CVE-2026-99288 (TCP DoS), mise à jour des correctifs GKE Ubuntu](https://docs.cloud.google.com/kubernetes-engine/security-bulletins#gcp-2026-088) — changement non substantiel : Déjà rejeté au radar du 21/11 ; l’ajout de versions corrigées Ubuntu ne change ni le risque (DoS sans évasion) ni la recommandation portée par le signal différé linux:cve-2026-98432.
- [Strands Box — CVE-2026-141517 (macOS)](https://aws.amazon.com/security/security-bulletins/rss/2026-207-aws/) — impact architectural non démontré : Défaut limité à l’exécution locale sur macOS d’un sandbox récent sans usage déclaré ; aucun effet sur l’exécution managée dans AgentCore runtime (microVM).
- [Claude Managed Agents for Amazon Bedrock (Preview)](https://aws.amazon.com/about-aws/whats-new/2026/12/claude-managed-agents-amazon-bedrock-preview/) — impact architectural non démontré : Nouveau canal de distribution d’un service déjà suivi (signal anthropic:managed-agents) sans contrat d’architecture nouveau démontré ; la gestion en code est couverte par le provider Terraform retenu.
- [OpenAI GPT-6.2 — changements de comportement de la Responses API](https://developers.openai.com/api/docs/changelog) — impact architectural non démontré : Changement propre aux nouveaux modèles, sans retrait d’un modèle existant ni usage OpenAI déclaré ; la fin de Flex est déjà suivie par le signal openai:responses:background-window-flex-wind-down.
- [GCP-2026-091 — VMware vCenter/ESXi (VMSA-2026-0011)](https://docs.cloud.google.com/support/bulletins#gcp-2026-091) — changement non substantiel : Déjà rejeté au radar du 27/11 ; hors stack déclarée.
- Exception quota OSS : 2 nouveau(x) projet(s) OSS éligible(s) pour 3 requis ; aucun candidat obligatoire, urgent ou de dépréciation n’a été évincé.
- Rendement : 11 fiches compactes et 6 rejets notables sur 98 éléments retenus par mots-clés, 60 titres seuls, 58 blocs de page et 39 dépôts de découverte (flux du 27/11 au 05/12, pages du 05/11 au 05/12). La semaine de re:Invent concentre l’essentiel du rendement côté AWS (identité des agents, passerelle d’inférence, chaîne d’approvisionnement, profilage) ; GCP livre une évolution GKE, un outil MCP IAM et une correction de sécurité Agent Studio ; IA livre un provider Terraform et un retrait de modèle. Deux dépôts de découverte retenus (un par flux). Les flux aws-eks-lifecycle, gke-security-bulletins et vertex-ai-release-notes n’ont produit aucun élément ; la voie AWS lifecycle n’a livré aucun changement retenu ; les lacunes datées des pages restent non parcourues.

## Sources consultées

- `aws-whats-new` — contrôle — [AWS IAM et EKS Pod Identity — identité d’agent et de workload SPIFFE (Preview)](https://aws.amazon.com/about-aws/whats-new/2026/12/aws-iam-agent-workload-identity/) — IAM agent and workload identity (Preview) ; EKS Pod Identity (Preview), toutes régions commerciales sauf Bahreïn et EAU ; publié le 2026-12-01 ; effet 2026-12-01 ; consulté le 2026-12-05 ; Annonce IAM : identité SPIFFE distincte du rôle, attestation par le service hôte, JWT et X.509 courts, CloudTrail, EKS et AgentCore, toutes régions commerciales.
- `aws-whats-new` — contrôle — [AWS IAM et EKS Pod Identity — identité d’agent et de workload SPIFFE (Preview)](https://aws.amazon.com/about-aws/whats-new/2026/12/eks-supports-iam-for-agents-preview/) — IAM agent and workload identity (Preview) ; EKS Pod Identity (Preview), toutes régions commerciales sauf Bahreïn et EAU ; publié le 2026-12-01 ; effet 2026-12-01 ; consulté le 2026-12-05 ; Annonce EKS : activation dans EKS Pod Identity, identité émise après vérification du pod, mTLS et accès tiers sans secret, sans surcoût, sauf Bahreïn et EAU.
- `aws-security-bulletins` — contrôle — [Language Servers for AWS — cinq CVE (consentement MCP, exécution de commande, limites d’espace de travail)](https://aws.amazon.com/security/security-bulletins/rss/2026-206-aws/) — Language Servers for AWS < 1.81.0 (npm @aws/lsp-codewhisperer < 0.0.130) ; corrigé en 1.81.0 ; publié le 2026-12-01 ; effet 2026-12-01 ; consulté le 2026-12-05 ; Bulletin 2026-206-AWS : cinq CVE, correctif 1.81.0 / 0.0.130, aucune solution de contournement, mise à jour automatique non garantie hors ligne.
- `anthropic-release-notes` — contrôle — [Claude Sonnet 4.5 — retrait sur la Claude API](https://platform.claude.com/docs/en/release-notes/overview) — claude-sonnet-4-5-20250929, alias claude-sonnet-4-5 ; remplaçant recommandé Claude Sonnet 5.5 ; publié le 2026-11-30 ; effet 2026-11-30 ; consulté le 2026-12-05 ; Note du 30/11/2026 : retrait de Claude Sonnet 4.5 sur la Claude API, erreurs systématiques, migration vers Sonnet 5.5.
- `gcp-release-notes` — contrôle — [Serveur MCP distant Resource Manager — outils de lecture et d’écriture des politiques IAM (Preview)](https://docs.cloud.google.com/release-notes#December_02_2026) — Resource Manager remote MCP server, outils get_*_iam_policy et set_*_iam_policy (Preview) ; publié le 2026-12-02 ; effet 2026-12-02 ; consulté le 2026-12-05 ; Section Resource Manager du 02/12/2026 : outils IAM get/set et endpoints MCP par niveau de hiérarchie, en Preview.
- `aws-whats-new` — contrôle — [AWS Continuum for software supply chain — blocage des paquets et serveurs MCP malveillants (Preview)](https://aws.amazon.com/about-aws/whats-new/2026/12/continuum-software-supply-chain-preview/) — Continuum for software supply chain, blocage en Preview publique (us-east-1, us-west-2, eu-central-1) ; images d’exécution en gated preview ; publié le 2026-12-01 ; effet 2026-12-01 ; consulté le 2026-12-05 ; Annonce : blocage avant installation de paquets et serveurs MCP, moteur comportemental, trois régions, facturation par évaluation, images durcies en gated preview.
- `github-trending` — découverte — [Infisical](https://github.com/Infisical/infisical) — v0.167.23 (04/12/2026) ; publié le 2026-12-04 ; effet inconnue ; consulté le 2026-12-05 ; Dépôt et releases lus : licence MIT/ee, Helm et opérateur Kubernetes, Agent Vault, outils MCP ajoutés en v0.167.18 à v0.167.22.
- `trendshift` — découverte — [mcpfs](https://github.com/openai/mcpfs) — dépôt openai/mcpfs, un commit, aucune release (démonstration développeur) ; publié le inconnue ; effet inconnue ; consulté le 2026-12-05 ; Dépôt lu : licence Apache-2.0, workspace Rust de cinq crates, backends FUSE et virtio-fs, jeton bearer par variable d’environnement, délai de 5 s par outil, avertissement « not production ready ».
- `aws-bedrock-history`, `aws-eks-lifecycle`, `gke-release-notes`, `vertex-ai-release-notes`, `gcp-security-bulletins`, `gke-security-bulletins`, `gcp-deprecation-policy`, `openai-api-changelog`, `openai-api-deprecations` — contrôle — deltas lus dans le cache local le 2026-12-05 via le digest ; candidats retenus ou écartés listés ci-dessus.
- `github-trending` et `trendshift` — découverte — consultés le 2026-12-05.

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
qualification_sources: []
coverage:
- domain: AWS
  lane: releases_features
  sources:
  - aws-whats-new
  - aws-bedrock-history
  scope: Annonces AWS générales et historique Bedrock ; disponibilité fournisseur, pas exposition locale.
  checked_at: '2026-12-05T21:00:38+01:00'
  from: '2026-11-05'
  through: '2026-12-05'
  result: aucun changement retenu
  complete: false
  note: 'aws-whats-new : flux plafonné, période 2026-11-27/2026-11-28 non couverte ; aws-bedrock-history : lacune 2026-09-07/2026-11-04'
- domain: AWS
  lane: security
  sources:
  - aws-security-bulletins
  scope: Bulletins de sécurité AWS (services, SDK, agents, EKS) ; exposition locale inconnue.
  checked_at: '2026-12-05T21:00:38+01:00'
  from: '2026-11-27'
  through: '2026-12-05'
  result: signal retenu
  complete: true
  note: Delta 2026-11-27/2026-12-05 collecté par script ; lecture ciblée via le digest.
- domain: AWS
  lane: lifecycle_deprecations
  sources:
  - aws-eks-lifecycle
  - aws-bedrock-history
  scope: Historique documentaire EKS et Bedrock ; inventaire local des versions inconnu.
  checked_at: '2026-12-05T21:00:38+01:00'
  from: '2026-11-05'
  through: '2026-12-05'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-11-04'
- domain: AWS
  lane: availability_quotas_costs
  sources:
  - aws-whats-new
  - aws-bedrock-history
  scope: Régions, quotas et coûts AWS/Bedrock annoncés ; pas d’exposition locale.
  checked_at: '2026-12-05T21:00:38+01:00'
  from: '2026-11-05'
  through: '2026-12-05'
  result: aucun changement retenu
  complete: false
  note: 'aws-whats-new : flux plafonné, période 2026-11-27/2026-11-28 non couverte ; aws-bedrock-history : lacune 2026-09-07/2026-11-04'
- domain: GCP
  lane: releases_features
  sources:
  - gcp-release-notes
  - gke-release-notes
  - vertex-ai-release-notes
  scope: Notes de version Google Cloud agrégées, GKE et Vertex AI ; disponibilité fournisseur, pas exposition locale.
  checked_at: '2026-12-05T21:00:38+01:00'
  from: '2026-11-27'
  through: '2026-12-05'
  result: signal retenu
  complete: true
  note: Delta 2026-11-27/2026-12-05 collecté par script ; lecture ciblée via le digest.
- domain: GCP
  lane: security
  sources:
  - gcp-security-bulletins
  - gke-security-bulletins
  scope: Bulletins de sécurité Google Cloud et GKE ; versions locales inconnues.
  checked_at: '2026-12-05T21:00:38+01:00'
  from: '2026-11-05'
  through: '2026-12-05'
  result: aucun changement retenu
  complete: false
  note: 'gcp-security-bulletins : lacune 2026-09-12/2026-11-04'
- domain: GCP
  lane: lifecycle_deprecations
  sources:
  - gcp-deprecation-policy
  - gke-release-notes
  - vertex-ai-release-notes
  scope: Politique de dépréciation, changements de comportement GKE/Vertex AI et sections Breaking/Deprecated GCP.
  checked_at: '2026-12-05T21:00:38+01:00'
  from: '2026-11-05'
  through: '2026-12-05'
  result: aucun changement retenu
  complete: false
  note: 'gcp-deprecation-policy : lacune 2026-09-12/2026-11-04'
- domain: GCP
  lane: availability_quotas_costs
  sources:
  - gcp-release-notes
  - vertex-ai-release-notes
  scope: Disponibilités régionales, machines et modèles GCP/Vertex AI ; pas d’exposition locale.
  checked_at: '2026-12-05T21:00:38+01:00'
  from: '2026-11-27'
  through: '2026-12-05'
  result: aucun changement retenu
  complete: true
  note: Delta 2026-11-27/2026-12-05 collecté par script ; lecture ciblée via le digest.
- domain: IA
  lane: releases_features
  sources:
  - aws-bedrock-history
  - vertex-ai-release-notes
  - openai-api-changelog
  - anthropic-release-notes
  scope: Changelogs OpenAI, Anthropic, Bedrock et Vertex AI ; disponibilité fournisseur, usage local inconnu.
  checked_at: '2026-12-05T21:00:38+01:00'
  from: '2026-11-05'
  through: '2026-12-05'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-11-04 ; openai-api-changelog : lacune 2026-09-12/2026-11-04 ; anthropic-release-notes : lacune 2026-09-12/2026-11-04'
- domain: IA
  lane: security
  sources:
  - aws-security-bulletins
  - gcp-security-bulletins
  scope: Bulletins AWS et GCP touchant SDK, serveurs MCP et agents ; exposition locale inconnue.
  checked_at: '2026-12-05T21:00:38+01:00'
  from: '2026-11-05'
  through: '2026-12-05'
  result: aucun changement retenu
  complete: false
  note: 'gcp-security-bulletins : lacune 2026-09-12/2026-11-04'
- domain: IA
  lane: lifecycle_deprecations
  sources:
  - aws-bedrock-history
  - vertex-ai-release-notes
  - openai-api-deprecations
  - anthropic-release-notes
  scope: Dépréciations de modèles et de versions d’API OpenAI, Anthropic, Bedrock et Vertex AI.
  checked_at: '2026-12-05T21:00:38+01:00'
  from: '2026-11-05'
  through: '2026-12-05'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-11-04 ; openai-api-deprecations : lacune 2026-09-12/2026-11-04 ; anthropic-release-notes : lacune 2026-09-12/2026-11-04'
- domain: IA
  lane: availability_quotas_costs
  sources:
  - aws-bedrock-history
  - vertex-ai-release-notes
  - openai-api-changelog
  - anthropic-release-notes
  scope: Canaux d’accès, régions, quotas et coûts des API IA.
  checked_at: '2026-12-05T21:00:38+01:00'
  from: '2026-11-05'
  through: '2026-12-05'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-11-04 ; openai-api-changelog : lacune 2026-09-12/2026-11-04 ; anthropic-release-notes : lacune 2026-09-12/2026-11-04'
```

## Sources en échec

- `aws-whats-new` — `2026-11-27/2026-11-28` — Flux plafonné à 100 éléments : période antérieure à l’élément le plus ancien non parcourue ; aucune absence de changement n’est déduite.
- `aws-bedrock-history` — `2026-09-07/2026-11-04` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `gcp-security-bulletins` — `2026-09-12/2026-11-04` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `gcp-deprecation-policy` — `2026-09-12/2026-11-04` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `openai-api-changelog` — `2026-09-12/2026-11-04` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `openai-api-deprecations` — `2026-09-12/2026-11-04` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `anthropic-release-notes` — `2026-09-12/2026-11-04` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
