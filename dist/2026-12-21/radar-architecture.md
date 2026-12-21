# Radar architecture — 21 décembre 2026
<!-- watchtower:2 -->
> **Tokens utilisés :** `non disponible` — compteur runtime non exposé.

Exposition locale commune : à qualifier. Couverture incomplète : AWS/releases_features, AWS/availability_quotas_costs — aws-whats-new : flux plafonné, période 2026-12-06/2026-12-10 non couverte ; aws-bedrock-history : lacune 2026-09-07/2026-11-20 ; AWS/lifecycle_deprecations — aws-bedrock-history : lacune 2026-09-07/2026-11-20 ; GCP/security, IA/security — gcp-security-bulletins : lacune 2026-09-12/2026-11-20 ; GCP/lifecycle_deprecations — gcp-deprecation-policy : lacune 2026-09-12/2026-11-20 ; IA/releases_features, IA/availability_quotas_costs — aws-bedrock-history : lacune 2026-09-07/2026-11-20 ; openai-api-changelog : lacune 2026-09-12/2026-11-20 ; anthropic-release-notes : lacune 2026-09-12/2026-11-20 ; IA/lifecycle_deprecations — aws-bedrock-history : lacune 2026-09-07/2026-11-20 ; openai-api-deprecations : lacune 2026-09-12/2026-11-20 ; anthropic-release-notes : lacune 2026-09-12/2026-11-20. Aucune absence de changement n’en est déduite.

## Vue d’ensemble

| Outil | Type | Pitch rapide | Lien vers la section |
|---|---|---|---|
| [Kubernetes CVE-2026-124275 — RCE du kube-apiserver par course sur les CRD (GCP-2026-094)](https://docs.cloud.google.com/kubernetes-engine/security-bulletins#gcp-2026-094) | plateforme · Kubernetes / GCP | Une faille Critical du kube-apiserver permet à un utilisateur autorisé à modifier des CRD d’exécuter du code sur le plan de contrôle ; seuls les plans de contrôle encore retenus par une fenêtre de maintenance restent à corriger sur GKE. | [Fiche](#kubernetes-cve-2026-124275--rce-du-kube-apiserver-par-course-sur-les-crd-gcp-2026-094) |
| [Kubernetes CVE-2026-126533 — exfiltration du jeton du garbage collector par redirection proxy (GCP-2026-095)](https://docs.cloud.google.com/kubernetes-engine/security-bulletins#gcp-2026-095) | plateforme · Kubernetes / GCP | Un droit d’écriture dans un seul namespace suffit à voler le jeton du garbage collector et à obtenir des droits sur tout le cluster ; correctifs et ValidatingAdmissionPolicy de mitigation sont publiés. | [Fiche](#kubernetes-cve-2026-126533--exfiltration-du-jeton-du-garbage-collector-par-redirection-proxy-gcp-2026-095) |
| [Cloud Scheduler — fin de l’authentification héritée vers Pub/Sub au 19/01/2027](https://docs.cloud.google.com/release-notes#December_15_2026) | service · GCP | À partir du 19/01/2027, Cloud Scheduler n’authentifiera ses jobs Pub/Sub que par son agent de service ; les projets dont l’agent n’a pas le rôle requis verront ces jobs échouer. | [Fiche](#cloud-scheduler--fin-de-lauthentification-héritée-vers-pubsub-au-19012027) |
| [OpenAI — arrêt de l’API de fine-tuning en libre-service](https://developers.openai.com/api/docs/changelog) | service · OpenAI | L’API de fine-tuning en libre-service d’OpenAI est arrêtée depuis le 15/12/2026 ; les modèles déjà affinés ne vivent plus que jusqu’à l’arrêt de leur modèle de base. | [Fiche](#openai--arrêt-de-lapi-de-fine-tuning-en-libre-service) |
| [terrafound](https://github.com/indent-com/terrafound) | outil · Nouveau projet OSS | Outil Apache-2.0 qui reconstruit un état Terraform ou OpenTofu perdu à partir du code, des journaux CI et d’appels AWS en lecture seule. | [Fiche](#terrafound) |
| [AI-IAM](https://github.com/huizhi-ai/AI-IAM) | plateforme · Nouveau projet OSS | Centre d’authentification MIT pour humains et agents IA, qui émet des jetons OAuth 2.0 et applique RBAC et audit via Apache APISIX et une passerelle MCP. | [Fiche](#ai-iam) |
| [NVIDIA NOCA](https://github.com/NVIDIA/NOCA) | outil · Nouveau projet OSS | Boîte à outils NVIDIA, Apache-2.0, pour étudier le confinement des agents de computer use : sandbox de l’agent séparé de la machine cible, approbations d’outils et actions enregistrées. | [Fiche](#nvidia-noca) |

## [Kubernetes CVE-2026-124275 — RCE du kube-apiserver par course sur les CRD (GCP-2026-094)](https://docs.cloud.google.com/kubernetes-engine/security-bulletins#gcp-2026-094)

- **Pitch rapide :** **Fait :** Le bulletin GKE GCP-2026-094 du 08/12/2026 (sévérité Critical) décrit CVE-2026-124275, une course de données que peut déclencher un utilisateur authentifié autorisé à créer, modifier ou patcher des CustomResourceDefinitions et à lire les ressources correspondantes, pouvant aboutir à une exécution de code dans le kube-apiserver ou à un déni de service ; seuls les plans de contrôle sont concernés, Google les a majoritairement mis à niveau avant publication, et les clusters retenus par une fenêtre ou une exclusion de maintenance doivent être mis à niveau manuellement. **Analyse :** La faille est dans Kubernetes lui-même, et le bulletin GKE n’en est qu’une source de distribution. Inférence : les clusters EKS et auto-gérés sont aussi concernés jusqu’à publication et application des correctifs par leur fournisseur, mais aucune source AWS de ce cycle ne le confirme.
- **Utilité :** Le risque porte sur les clusters où des équipes ou des opérateurs non administrateurs peuvent créer ou modifier des CRD, cas fréquent sur les plateformes multi-équipes avec opérateurs. Sur GKE, la mise à niveau du plan de contrôle suffit et les nœuds ne sont pas concernés. Limites : l’avis amont et les versions EKS corrigées n’ont pas été lus. À qualifier : versions des plans de contrôle GKE et EKS, fenêtres et exclusions de maintenance, et liste des sujets RBAC autorisés sur `customresourcedefinitions`. Niveau : normal ; exposition locale : exposition inconnue (versions des plans de contrôle GKE/EKS et droits CRD non inventoriés). **Décision :** qualification par `plateforme Kubernetes`, réexamen le 04/01/2027 ; succès = Avant le 04/01/2027, chaque plan de contrôle GKE inventorié est sur une version corrigée listée par GCP-2026-094, et le statut du correctif est connu pour chaque cluster EKS.
- **Repères de comparaison :** Restreindre le RBAC sur les CRD aux administrateurs ; ValidatingAdmissionPolicy de contrôle des CRD ; canal de release GKE Rapid pour les correctifs

### Pitch détaillé

Cette faille arrive la même semaine que CVE-2026-126533 (GCP-2026-095) et GCP-2026-097, qui exploitent elles aussi des droits délégués à l’intérieur d’un cluster. Ensemble, elles montrent qu’un modèle multi-locataire fondé sur les namespaces et le RBAC dépend directement de la cadence de mise à niveau du plan de contrôle.

## [Kubernetes CVE-2026-126533 — exfiltration du jeton du garbage collector par redirection proxy (GCP-2026-095)](https://docs.cloud.google.com/kubernetes-engine/security-bulletins#gcp-2026-095)

- **Pitch rapide :** **Fait :** Le bulletin GKE GCP-2026-095 du 10/12/2026 (sévérité High) décrit CVE-2026-126533, une faille du kube-controller-manager et du metadata client de client-go qui permet à un utilisateur capable de créer un objet dans un namespace et de contrôler un endpoint HTTP servi par un Pod, un Service ou un Node d’exfiltrer le jeton de `generic-garbage-collector` par une redirection 302 sur une sous-ressource proxy, avec à la clé des droits cluster-wide sur GKE Standard et root sur les nœuds Autopilot ; Google publie des versions corrigées et une ValidatingAdmissionPolicy de mitigation. **Analyse :** L’attaque détourne un composant système légitime, le garbage collector, vers un endpoint contrôlé par l’attaquant au moyen d’une redirection HTTP. Inférence : la désactivation de l’egress du plan de contrôle (`--control-plane-egress=NONE` sur GKE) devient une mesure de défense en profondeur et plus seulement un choix réseau.
- **Utilité :** L’isolation entre locataires d’un cluster partagé ne tient plus tant que le plan de contrôle n’est pas corrigé ; GKE Sandbox (gVisor) ne protège pas, car l’exploitation passe par l’API server. La mitigation par ValidatingAdmissionPolicy se déploie sans redémarrage et sert de solution d’attente. Limites : faille amont, versions corrigées pour EKS non vérifiées. À qualifier : clusters partagés entre équipes, versions des plans de contrôle et configuration de l’egress du plan de contrôle. Niveau : normal ; exposition locale : exposition inconnue (versions des plans de contrôle, egress du plan de contrôle et modèle multi-locataire non inventoriés). **Décision :** qualification par `plateforme Kubernetes`, réexamen le 04/01/2027 ; succès = Avant le 04/01/2027, chaque cluster inventorié est sur une version corrigée ou porte la ValidatingAdmissionPolicy deny-garbage-collector-proxy, et l’exception éventuelle est documentée.
- **Repères de comparaison :** ValidatingAdmissionPolicy deny-garbage-collector-proxy ; egress du plan de contrôle désactivé ; clusters dédiés par locataire

## [Cloud Scheduler — fin de l’authentification héritée vers Pub/Sub au 19/01/2027](https://docs.cloud.google.com/release-notes#December_15_2026)

- **Pitch rapide :** **Fait :** Google a annoncé le 15/12/2026 qu’à partir du 19/01/2027, avec un déploiement progressif par région, Cloud Scheduler n’authentifiera plus les jobs ciblant Pub/Sub que par l’agent de service Cloud Scheduler ; aucune action n’est requise si cet agent possède déjà le rôle `roles/cloudscheduler.serviceAgent`. **Analyse :** Le changement retire un mode d’authentification hérité au profit de l’identité gérée par Google. Inférence : les projets créés il y a longtemps ou dont l’agent de service a perdu son rôle par une politique IAM restrictive sont les plus exposés.
- **Utilité :** Le contrôle se limite à vérifier un rôle sur un agent de service par projet, et peut s’automatiser en Terraform (`google_project_iam_member`). Le déploiement est progressif par région, donc une panne ne serait pas simultanée partout. Limites : la note ne précise ni la liste des jobs concernés ni le message d’erreur attendu. À qualifier : projets utilisant Cloud Scheduler vers Pub/Sub et rôle de leur agent de service. Niveau : normal ; exposition locale : exposition inconnue (jobs Cloud Scheduler et rôles de l’agent de service non inventoriés). **Décision :** qualification par `plateforme GCP`, réexamen le 04/01/2027 ; succès = Avant le 04/01/2027, chaque projet GCP qui utilise Cloud Scheduler vers Pub/Sub a un agent de service doté de `roles/cloudscheduler.serviceAgent`, de préférence déclaré en Terraform.
- **Repères de comparaison :** Déclaration Terraform du rôle de l’agent de service ; Eventarc ; Workflows avec planification

## [OpenAI — arrêt de l’API de fine-tuning en libre-service](https://developers.openai.com/api/docs/changelog)

- **Pitch rapide :** **Fait :** Le changelog OpenAI indique que l’API de fine-tuning en libre-service (`v1/fine_tuning`) a été arrêtée le 15/12/2026 : il n’est plus possible de créer de jobs ni de consulter leur historique ; `GET /v1/models` liste les modèles affinés accessibles, utilisables en inférence jusqu’à l’arrêt de leur modèle de base. **Analyse :** L’arrêt supprime à la fois la création de jobs et l’accès à leur historique, donc la traçabilité de l’entraînement des modèles affinés. Inférence : un modèle affiné devient un actif à durée de vie limitée sans chemin de réentraînement chez le même fournisseur.
- **Utilité :** Toute chaîne MLOps qui réentraîne périodiquement un modèle OpenAI casse, et les applications qui servent un modèle affiné doivent prévoir une migration avant la fin de vie du modèle de base. Les alternatives sont l’ingénierie de prompt et le RAG sur un modèle récent, ou un affinage sur Bedrock, Vertex AI ou un modèle ouvert. Limites : le changelog ne donne pas les dates d’arrêt par modèle de base. À qualifier : présence de modèles affinés OpenAI dans les projets et dates de retrait de leurs modèles de base. Niveau : normal ; exposition locale : exposition inconnue (usage du fine-tuning OpenAI non inventorié). **Décision :** qualification par `plateforme IA`, réexamen le 04/01/2027 ; succès = Avant le 04/01/2027, la liste des modèles affinés OpenAI accessibles (`GET /v1/models`) est établie avec la date de retrait de chaque modèle de base, ou leur absence est confirmée.
- **Repères de comparaison :** Affinage sur Amazon Bedrock ou Vertex AI ; RAG et prompts sur un modèle récent ; post-entraînement de modèles ouverts

## [terrafound](https://github.com/indent-com/terrafound)

- **Pitch rapide :** **Fait :** Le dépôt indent-com/terrafound (Apache-2.0, créé le 10/12/2026) reconstruit un état Terraform ou OpenTofu à partir du code en planifiant contre un état vide, puis retrouve l’identifiant d’import de chaque adresse via une liste fournie, d’anciens journaux CI ou fichiers d’état, des règles pour environ 110 types de ressources et des appels AWS en lecture seule, et produit un rapport des écarts restants, afin notamment de déplacer un état d’HCP Terraform vers un bucket S3. **Analyse :** Le projet traite l’état Terraform comme une donnée reconstructible plutôt que comme un point unique de défaillance. Inférence : il ouvre aussi une voie de sortie d’HCP Terraform vers un backend S3, sujet sensible depuis les changements de licence et d’offre de HashiCorp.
- **Utilité :** Utile comme outil de PRA de l’IaC quand l’état est corrompu, supprimé ou inaccessible, et comme aide à une migration de backend. Le rapport des écarts restants permet de vérifier la reconstruction avant tout `apply`. Limites : projet de quelques jours d’un seul éditeur, couverture centrée sur AWS (environ 110 types de ressources dérivables), à n’utiliser que sur une copie et avec revue du plan. À qualifier : backends d’état utilisés, sauvegarde et versionnement des états existants. Niveau : signal faible ; exposition locale : exposition inconnue (backends d’état Terraform non inventoriés). **Décision :** surveillance par `IaC`, réexamen le 20/01/2027 ; succès = Au réexamen, la procédure de reprise d’un état Terraform perdu est documentée (versionnement du backend, sauvegardes, outil de reconstruction éventuel) pour les états inventoriés.
- **Repères de comparaison :** Versionnement S3 du backend d’état ; terraform import en blocs ; Terraformer

## [AI-IAM](https://github.com/huizhi-ai/AI-IAM)

- **Pitch rapide :** **Fait :** Le dépôt huizhi-ai/AI-IAM (MIT, créé le 16/12/2026) fournit un centre d’authentification auto-hébergé et multi-locataire pour humains et agents IA, construit sur Java 17, Spring Boot, PostgreSQL et Vue, qui émet des jetons OAuth 2.0 (code d’autorisation + PKCE, échange de jetons, clés de service), gère RBAC et lots de permissions, et applique ces droits via Apache APISIX et une passerelle MCP auditable (Streamable HTTP et SSE). **Analyse :** AI-IAM traite chaque agent comme un client OAuth avec scopes et audiences, ce qui remplace les clés d’API statiques par des jetons délégués et révocables. Inférence : le même résultat peut être obtenu avec l’IdP existant et une passerelle MCP, la valeur du projet tenant surtout à son intégration prête à l’emploi.
- **Utilité :** Pour une organisation qui multiplie les agents connectés à des outils internes, le projet montre une architecture complète : identité, lots de permissions, échange de jetons et point d’application unique devant MCP et les API. Limites : projet de quelques jours, sans audit de sécurité ni historique d’exploitation, sur une pile Java/APISIX absente de la stack connue. À qualifier : nombre d’agents et d’outils exposés, IdP en place et besoin d’une passerelle MCP. Niveau : normal ; exposition locale : exposition inconnue (aucune passerelle MCP ni IAM d’agents déployé connu). **Décision :** surveillance par `sécurité IA`, réexamen le 20/01/2027 ; succès = Au réexamen, le modèle d’identité des agents (IdP existant, passerelle MCP, jetons délégués) est décrit et comparé à AI-IAM et à agentgateway.
- **Repères de comparaison :** agentgateway ; Keycloak avec échange de jetons ; AWS IAM Agent Identity et GCP Agent Identity

## [NVIDIA NOCA](https://github.com/NVIDIA/NOCA)

- **Pitch rapide :** **Fait :** Le dépôt NVIDIA/NOCA (Apache-2.0, créé le 21/07/2026) est une boîte à outils expérimentale qui exécute un agent de computer use et sa CLI dans un sandbox NVIDIA OpenShell, avec contrôles d’accès au système de fichiers et au réseau, contre une machine cible séparée, afin d’étudier l’effet des politiques de sandbox, de la séparation des identifiants et des approbations d’outils, en enregistrant les actions réalisées. **Analyse :** NOCA décrit une architecture de référence plutôt qu’un produit : l’agent, son sandbox OpenShell et la machine pilotée sont trois zones de confiance distinctes. Inférence : ce découpage est un bon modèle pour évaluer les offres managées de computer use avant tout usage en production.
- **Utilité :** Pour une équipe qui envisage des agents qui pilotent des postes ou des navigateurs, NOCA permet de mesurer de façon reproductible l’effet des politiques réseau et fichiers, de la séparation des identifiants et des approbations d’outils. Limites : outil explicitement expérimental destiné à la recherche, pas à l’exploitation. À qualifier : existence d’un cas d’usage de computer use et exigences de confinement associées. Niveau : normal ; exposition locale : exposition inconnue (aucun agent de computer use déployé connu). **Décision :** surveillance par `sécurité IA`, réexamen le 20/01/2027 ; succès = Au réexamen, une décision écrite indique si un cas d’usage de computer use existe et, le cas échéant, quels contrôles de NOCA (sandbox, identifiants, approbations) en sont des prérequis.
- **Repères de comparaison :** NVIDIA OpenShell ; Kubernetes agent-sandbox ; offres managées de computer use des fournisseurs de modèles

## Sujets écartés

- Hors capacité après classement déterministe (7 sujets publiés) : [GKE GCP-2026-097 — élévation de privilèges par compte de service de nœud via ComputeClass](https://docs.cloud.google.com/kubernetes-engine/security-bulletins#gcp-2026-097) ; [CloudWatch Logs — livraison OTLP par filtres d’abonnement](https://aws.amazon.com/about-aws/whats-new/2026/12/cloudwatch-logs-otlp-delivery/) ; [Elastic on Google Cloud (Preview)](https://docs.cloud.google.com/release-notes#December_08_2026) ; [Agent Gateway GCP — politiques CEL sur les appels d’outils MCP et budgets de tokens (Preview)](https://docs.cloud.google.com/release-notes#December_18_2026) ; [Provider Terraform anthropics/anthropic (beta)](https://platform.claude.com/docs/en/release-notes/overview) ; [AWS Lambda Deploy GitHub Action — divulgation d’identifiants (CVE-2026-155687, CVE-2026-155688)](https://aws.amazon.com/security/security-bulletins/rss/2026-234-aws/) ; [Bedrock — taux de décompte des tokens de sortie publié sur les fiches des modèles Anthropic](https://docs.aws.amazon.com/bedrock/latest/userguide/doc-history.html) ; [dlp-guardrail](https://github.com/PavelDemyanenko/dlp-guardrail).
- [Rattle](https://github.com/anthropics/rattle) — impact architectural non démontré : Préversion de recherche non maintenue et non auditée ; aucune conséquence identifiable sur une architecture de plateforme ou son exploitation.
- [Harness²](https://github.com/google-research/harness2) — impact architectural non démontré : Travail de recherche évalué sur benchmarks ; pas de composant déployable ni d’effet d’exploitation identifiable.
- [Omega](https://github.com/future-agi/omega) — impact architectural non démontré : Framework applicatif dont les performances reposent sur des évaluations internes de l’éditeur ; pas de différenciation de plateforme vérifiable face aux frameworks d’agents déjà suivis.
- [openai/plugins](https://github.com/openai/plugins) — impact architectural non démontré : Aucune licence déclarée par l’API GitHub : statut open source non vérifié ; catalogue sans description ni conséquence d’architecture établie.
- [AWS Service Availability Updates du 15/12/2026](https://aws.amazon.com/about-aws/whats-new/2026/12/aws-service-availability-updates/) — impact architectural non démontré : Services périphériques à la stack déclarée, échéances en 2027-2028 ; aucune dépendance connue.
- [Bedrock — modèles Stability AI en Legacy](https://docs.aws.amazon.com/bedrock/latest/userguide/doc-history.html) — impact architectural non démontré : Modèles de génération d’images hors des cas d’usage IA déclarés ; échéance lointaine.
- [AWS WAF et Network Firewall — détection des Agentic Offensive Frameworks](https://aws.amazon.com/about-aws/whats-new/2026/12/aws-waf-detects-agentic-frameworks/) — impact architectural non démontré : Mise à jour de contenu de règles managées existantes, sans changement de contrat ni d’architecture ; bénéfice automatique pour les groupes déjà activés.
- [Decepticon](https://github.com/BitterSecurity/Decepticon) — impact architectural non démontré : Outil offensif hors périmètre plateforme ; licence et page canonique non vérifiées.
- Exception quota OSS : 3 nouveau(x) projet(s) OSS éligible(s) pour 4 requis ; aucun candidat obligatoire, urgent ou de dépréciation n’a été évincé.
- Rendement : 15 fiches compactes et 8 rejets notables. Les flux AWS (100 annonces, flux plafonné avant le 11/12), bulletins AWS (26), GCP (15 journées de notes), GKE et les pages OpenAI, Anthropic et Bedrock ont été parcourus en entier dans le digest ; la plupart des éléments sont des disponibilités régionales, des correctifs de produits périphériques (FreeRTOS, RDS Oracle, Amazon Connect) ou des sujets déjà suivis. Onze nouveautés fournisseurs franchissent les trois filtres, dont trois vulnérabilités Kubernetes/GKE publiées par Google entre le 08/12 et le 11/12. La découverte open source a extrait 142 dépôts : la majorité est hors périmètre (applications de bureau, médias, jeux, contenus adultes), promotionnelle, sans licence ou constituée de kits de skills générés en série ; quatre nouveaux projets franchissent les trois filtres après lecture du README (terrafound, dlp-guardrail, NOCA, AI-IAM). cncf-maturity n’a aucun changement de maturité dans la fenêtre. vertex-ai-release-notes est vide sur le delta ; les notes Vertex/Gemini Agent Platform ont été lues via gcp-release-notes.

## Sources consultées

- `gke-security-bulletins` — contrôle — [Kubernetes CVE-2026-124275 — RCE du kube-apiserver par course sur les CRD (GCP-2026-094)](https://docs.cloud.google.com/kubernetes-engine/security-bulletins#gcp-2026-094) — plans de contrôle GKE non corrigés (toutes versions mineures, y compris antérieures à 1.32) ; correctifs 1.32.13-gke.3169000, 1.33.13-gke.2480000 et suivants recommandés ; publié le 2026-12-08 ; effet 2026-12-08 ; consulté le 2026-12-21 ; Bulletin lu : Critical, CVE-2026-124275, plans de contrôle seuls affectés, nœuds non concernés, liste des versions corrigées de 1.32 à 1.37, clusters sans utilisateurs non fiables ayant des droits CRD non exploitables.
- `gke-security-bulletins` — contrôle — [Kubernetes CVE-2026-126533 — exfiltration du jeton du garbage collector par redirection proxy (GCP-2026-095)](https://docs.cloud.google.com/kubernetes-engine/security-bulletins#gcp-2026-095) — kube-controller-manager et client-go (metadata client) ; correctifs GKE 1.32.13-gke.3483000, 1.33.13-gke.2754000, 1.34.13-gke.1358000, 1.35.11-gke.1181000, 1.36.7-gke.1045000, 1.37.3-gke.1354000 et suivants ; publié le 2026-12-10 ; effet 2026-12-10 ; consulté le 2026-12-21 ; Bulletin lu : configurations affectées (Standard, Autopilot, GKE Sandbox, clusters privés sauf egress du plan de contrôle désactivé), versions corrigées, mitigation deny-garbage-collector-proxy.
- `gcp-release-notes` — contrôle — [Cloud Scheduler — fin de l’authentification héritée vers Pub/Sub au 19/01/2027](https://docs.cloud.google.com/release-notes#December_15_2026) — Cloud Scheduler, jobs à cible Pub/Sub ; échéance 19/01/2027 ; publié le 2026-12-15 ; effet 2027-01-19 ; consulté le 2026-12-21 ; Note Deprecated lue : authentification par l’agent de service uniquement à partir du 19/01/2027, condition sur roles/cloudscheduler.serviceAgent.
- `openai-api-changelog` — contrôle — [OpenAI — arrêt de l’API de fine-tuning en libre-service](https://developers.openai.com/api/docs/changelog) — v1/fine_tuning, arrêt le 15/12/2026 ; publié le 2026-12-15 ; effet 2026-12-15 ; consulté le 2026-12-21 ; Entrée du 15/12/2026 lue : arrêt de v1/fine_tuning, inférence maintenue jusqu’à l’arrêt du modèle de base.
- `github-new-cloud` — découverte — [terrafound](https://github.com/indent-com/terrafound) — branche principale active le 15/12/2026 ; publié le 2026-12-10 ; effet inconnue ; consulté le 2026-12-21 ; README lu : licence Apache-2.0, fonctionnement en deux étapes, sources d’identifiants, focalisation AWS, compatibilité OpenTofu.
- `github-new-ai` — découverte — [AI-IAM](https://github.com/huizhi-ai/AI-IAM) — branche principale active le 21/12/2026 ; publié le 2026-12-16 ; effet inconnue ; consulté le 2026-12-21 ; README lu : licence MIT, OAuth 2.0 + PKCE, multi-locataire, APISIX, passerelle MCP, pile technique.
- `trendshift` — découverte — [NVIDIA NOCA](https://github.com/NVIDIA/NOCA) — branche principale active le 21/12/2026 ; publié le 2026-12-21 ; effet inconnue ; consulté le 2026-12-21 ; README lu : licence Apache-2.0, statut expérimental, sandbox OpenShell séparé de la machine cible, axes de recherche sur les contrôles de sécurité.
- `aws-whats-new`, `aws-bedrock-history`, `aws-security-bulletins`, `aws-eks-lifecycle`, `gke-release-notes`, `vertex-ai-release-notes`, `gcp-security-bulletins`, `gcp-deprecation-policy`, `anthropic-release-notes`, `openai-api-deprecations` — contrôle — deltas lus dans le cache local le 2026-12-21 via le digest ; candidats retenus ou écartés listés ci-dessus.
- `github-trending` et `trendshift` et `github-new-ai` et `github-new-cloud` et `hn-show` et `cncf-maturity` — découverte — consultés le 2026-12-21.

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
  checked_at: '2026-12-21T18:41:57+01:00'
  from: '2026-11-21'
  through: '2026-12-21'
  result: signal retenu
  complete: false
  note: 'aws-whats-new : flux plafonné, période 2026-12-06/2026-12-10 non couverte ; aws-bedrock-history : lacune 2026-09-07/2026-11-20'
- domain: AWS
  lane: security
  sources:
  - aws-security-bulletins
  scope: Bulletins de sécurité AWS (services, SDK, agents, EKS) ; exposition locale inconnue.
  checked_at: '2026-12-21T18:41:57+01:00'
  from: '2026-12-06'
  through: '2026-12-21'
  result: aucun changement retenu
  complete: true
  note: Delta 2026-12-06/2026-12-21 collecté par script ; lecture ciblée via le digest.
- domain: AWS
  lane: lifecycle_deprecations
  sources:
  - aws-eks-lifecycle
  - aws-bedrock-history
  scope: Historique documentaire EKS et Bedrock ; inventaire local des versions inconnu.
  checked_at: '2026-12-21T18:41:57+01:00'
  from: '2026-11-21'
  through: '2026-12-21'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-11-20'
- domain: AWS
  lane: availability_quotas_costs
  sources:
  - aws-whats-new
  - aws-bedrock-history
  scope: Régions, quotas et coûts AWS/Bedrock annoncés ; pas d’exposition locale.
  checked_at: '2026-12-21T18:41:57+01:00'
  from: '2026-11-21'
  through: '2026-12-21'
  result: aucun changement retenu
  complete: false
  note: 'aws-whats-new : flux plafonné, période 2026-12-06/2026-12-10 non couverte ; aws-bedrock-history : lacune 2026-09-07/2026-11-20'
- domain: GCP
  lane: releases_features
  sources:
  - gcp-release-notes
  - gke-release-notes
  - vertex-ai-release-notes
  scope: Notes de version Google Cloud agrégées, GKE et Vertex AI ; disponibilité fournisseur, pas exposition locale.
  checked_at: '2026-12-21T18:41:57+01:00'
  from: '2026-12-06'
  through: '2026-12-21'
  result: aucun changement retenu
  complete: true
  note: Delta 2026-12-06/2026-12-21 collecté par script ; lecture ciblée via le digest.
- domain: GCP
  lane: security
  sources:
  - gcp-security-bulletins
  - gke-security-bulletins
  scope: Bulletins de sécurité Google Cloud et GKE ; versions locales inconnues.
  checked_at: '2026-12-21T18:41:57+01:00'
  from: '2026-11-21'
  through: '2026-12-21'
  result: signal retenu
  complete: false
  note: 'gcp-security-bulletins : lacune 2026-09-12/2026-11-20'
- domain: GCP
  lane: lifecycle_deprecations
  sources:
  - gcp-deprecation-policy
  - gke-release-notes
  - vertex-ai-release-notes
  scope: Politique de dépréciation, changements de comportement GKE/Vertex AI et sections Breaking/Deprecated GCP.
  checked_at: '2026-12-21T18:41:57+01:00'
  from: '2026-11-21'
  through: '2026-12-21'
  result: signal retenu
  complete: false
  note: 'gcp-deprecation-policy : lacune 2026-09-12/2026-11-20'
- domain: GCP
  lane: availability_quotas_costs
  sources:
  - gcp-release-notes
  - vertex-ai-release-notes
  scope: Disponibilités régionales, machines et modèles GCP/Vertex AI ; pas d’exposition locale.
  checked_at: '2026-12-21T18:41:57+01:00'
  from: '2026-12-06'
  through: '2026-12-21'
  result: aucun changement retenu
  complete: true
  note: Delta 2026-12-06/2026-12-21 collecté par script ; lecture ciblée via le digest.
- domain: IA
  lane: releases_features
  sources:
  - aws-bedrock-history
  - vertex-ai-release-notes
  - openai-api-changelog
  - anthropic-release-notes
  scope: Changelogs OpenAI, Anthropic, Bedrock et Vertex AI ; disponibilité fournisseur, usage local inconnu.
  checked_at: '2026-12-21T18:41:57+01:00'
  from: '2026-11-21'
  through: '2026-12-21'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-11-20 ; openai-api-changelog : lacune 2026-09-12/2026-11-20 ; anthropic-release-notes : lacune 2026-09-12/2026-11-20'
- domain: IA
  lane: security
  sources:
  - aws-security-bulletins
  - gcp-security-bulletins
  scope: Bulletins AWS et GCP touchant SDK, serveurs MCP et agents ; exposition locale inconnue.
  checked_at: '2026-12-21T18:41:57+01:00'
  from: '2026-11-21'
  through: '2026-12-21'
  result: signal retenu
  complete: false
  note: 'gcp-security-bulletins : lacune 2026-09-12/2026-11-20'
- domain: IA
  lane: lifecycle_deprecations
  sources:
  - aws-bedrock-history
  - vertex-ai-release-notes
  - openai-api-deprecations
  - anthropic-release-notes
  scope: Dépréciations de modèles et de versions d’API OpenAI, Anthropic, Bedrock et Vertex AI.
  checked_at: '2026-12-21T18:41:57+01:00'
  from: '2026-11-21'
  through: '2026-12-21'
  result: signal retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-11-20 ; openai-api-deprecations : lacune 2026-09-12/2026-11-20 ; anthropic-release-notes : lacune 2026-09-12/2026-11-20'
- domain: IA
  lane: availability_quotas_costs
  sources:
  - aws-bedrock-history
  - vertex-ai-release-notes
  - openai-api-changelog
  - anthropic-release-notes
  scope: Canaux d’accès, régions, quotas et coûts des API IA.
  checked_at: '2026-12-21T18:41:57+01:00'
  from: '2026-11-21'
  through: '2026-12-21'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-11-20 ; openai-api-changelog : lacune 2026-09-12/2026-11-20 ; anthropic-release-notes : lacune 2026-09-12/2026-11-20'
```

## Sources en échec

- `aws-whats-new` — `2026-12-06/2026-12-10` — Flux plafonné à 100 éléments : période antérieure à l’élément le plus ancien non parcourue ; aucune absence de changement n’est déduite.
- `aws-bedrock-history` — `2026-09-07/2026-11-20` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `gcp-security-bulletins` — `2026-09-12/2026-11-20` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `gcp-deprecation-policy` — `2026-09-12/2026-11-20` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `openai-api-changelog` — `2026-09-12/2026-11-20` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `openai-api-deprecations` — `2026-09-12/2026-11-20` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `anthropic-release-notes` — `2026-09-12/2026-11-20` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
