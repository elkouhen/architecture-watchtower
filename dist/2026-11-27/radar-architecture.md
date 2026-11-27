# Radar architecture — 27 novembre 2026
<!-- watchtower:2 -->
> **Tokens utilisés :** `non disponible` — compteur runtime non exposé.

Exposition locale commune : à qualifier. Couverture incomplète : AWS/releases_features, AWS/lifecycle_deprecations, AWS/availability_quotas_costs — aws-bedrock-history : lacune 2026-09-07/2026-10-27 ; GCP/security, IA/security — gcp-security-bulletins : lacune 2026-09-12/2026-10-27 ; GCP/lifecycle_deprecations — gcp-deprecation-policy : lacune 2026-09-12/2026-10-27 ; IA/releases_features, IA/availability_quotas_costs — aws-bedrock-history : lacune 2026-09-07/2026-10-27 ; openai-api-changelog : lacune 2026-09-12/2026-10-27 ; anthropic-release-notes : lacune 2026-09-12/2026-10-27 ; IA/lifecycle_deprecations — aws-bedrock-history : lacune 2026-09-07/2026-10-27 ; openai-api-deprecations : lacune 2026-09-12/2026-10-27 ; anthropic-release-notes : lacune 2026-09-12/2026-10-27. Aucune absence de changement n’en est déduite.

## Vue d’ensemble

| Outil | Type | Pitch rapide | Lien vers la section |
|---|---|---|---|
| [Amazon ECS MCP Server — CVE-2026-135614 (contournement de la rédaction)](https://aws.amazon.com/security/security-bulletins/rss/2026-200-aws/) | outil · AWS | Le serveur MCP ECS d’AWS renvoyait sans rédaction variables d’environnement et références de secrets : une fuite exploitable par injection de prompt via un outil MCP doté des identifiants de l’opérateur. | [Fiche](#amazon-ecs-mcp-server--cve-2026-135614-contournement-de-la-rédaction) |
| [Amazon OpenSearch Service — CVE-2026-135414 (SSRF via dépôt de snapshots)](https://aws.amazon.com/security/security-bulletins/rss/2026-201-aws/) | service · AWS | SSRF dans Amazon OpenSearch Service : un détenteur des droits snapshot pouvait faire émettre des requêtes par les nœuds gérés ; la correction exige une mise à jour du service software. | [Fiche](#amazon-opensearch-service--cve-2026-135414-ssrf-via-dépôt-de-snapshots) |
| [ELB for Envoy — disponibilité générale](https://aws.amazon.com/about-aws/whats-new/2026/11/elastic-load-balancing-for-envoy-generally-available) | service · AWS | AWS rend GA un ELB exécutant Envoy en managé, qui reprend configurations, extensions et ressources Gateway API existantes et délègue patching et capacité. | [Fiche](#elb-for-envoy--disponibilité-générale) |
| [AWS WAF AI Security et API Portal — découverte et protection des endpoints LLM, MCP et A2A](https://aws.amazon.com/about-aws/whats-new/2026/11/waf-ai-endpoint-discovery-protection/) | service · AWS | AWS inventorie automatiquement les endpoints LLM, MCP et A2A d’une Organization et les protège par un groupe de règles WAF dédié adossé à Bedrock Guardrails. | [Fiche](#aws-waf-ai-security-et-api-portal--découverte-et-protection-des-endpoints-llm-mcp-et-a2a) |
| [BigQuery Storage API v1beta1 — arrêt le 31/08/2027](https://docs.cloud.google.com/release-notes#November_25_2026) | service · GCP | Google arrête l’API BigQuery Storage v1beta1 le 31/08/2027 ; l’accès est déjà restreint aux projets qui l’utilisaient avant septembre. | [Fiche](#bigquery-storage-api-v1beta1--arrêt-le-31082027) |
| [CLI-Anything](https://github.com/HKUDS/CLI-Anything) | outil · Nouveau projet OSS | CLI-Anything génère des CLI à sortie JSON et des skills pour rendre des logiciels existants pilotables par des agents, une alternative concrète aux serveurs MCP. | [Fiche](#cli-anything) |
| [openset-llm](https://github.com/opensetlabs/openset-llm) | outil · Nouveau projet OSS | openset-llm sert un modèle 27B ternaire sur CPU dans 8 Go de RAM via une API compatible OpenAI ; les performances annoncées restent à reproduire. | [Fiche](#openset-llm) |

## [Amazon ECS MCP Server — CVE-2026-135614 (contournement de la rédaction)](https://aws.amazon.com/security/security-bulletins/rss/2026-200-aws/)

- **Pitch rapide :** **Fait :** Le bulletin 2026-200-AWS (24/11/2026) décrit CVE-2026-135614 dans awslabs.ecs-mcp-server avant 0.1.36 ; avec le réglage par défaut, l’outil de diagnostic renvoyait les valeurs des variables d’environnement et les références de secrets des task definitions ECS sans rédaction, ce qu’un acteur capable d’influencer l’entrée de l’agent, par exemple par injection de prompt, pouvait obtenir. **Analyse :** Le défaut ne vient pas du protocole MCP mais d’une rédaction qui ne s’appliquait pas avec le réglage par défaut ; l’agent héritant des identifiants de l’opérateur, toute donnée renvoyée par un outil devient exfiltrable par une entrée non fiable. Inférence : les autres serveurs MCP awslabs installés localement par les développeurs suivent le même modèle de confiance et méritent le même inventaire.
- **Utilité :** Le correctif est une simple montée en 0.1.36, mais ces serveurs sont souvent installés via uvx ou pip sur les postes et dans les assistants de code, hors de toute gestion de parc. Le risque concret porte sur les secrets en clair dans les variables d’environnement des task definitions ; les références Secrets Manager ou SSM ne révèlent qu’un nom. Restent à qualifier : usage d’awslabs.ecs-mcp-server et d’autres serveurs MCP AWS, rôles IAM utilisés par les agents et présence de secrets en clair dans les task definitions. Niveau : normal ; exposition locale : exposition inconnue (usage de serveurs MCP AWS par des agents ou assistants non inventorié). **Décision :** qualification par `sécurité plateforme et outillage IA`, réexamen le 11/12/2026 ; succès = Inventaire des serveurs MCP AWS utilisés (postes, assistants, CI) avec version ; toute instance d’ecs-mcp-server est en 0.1.36 ou plus, et les secrets en clair dans les task definitions ECS sont identifiés au 11/12/2026.
- **Repères de comparaison :** Montée en version 0.1.36 ; Rôle IAM en lecture seule dédié à l’agent ; Secrets via Secrets Manager plutôt que variables en clair

### Pitch détaillé

Conséquence transverse : avec WAF AI Security annoncé la même semaine, AWS outille la protection des endpoints MCP exposés, mais les serveurs MCP locaux exécutés avec les identifiants de l’opérateur restent hors de ce périmètre et relèvent du moindre privilège IAM.

## [Amazon OpenSearch Service — CVE-2026-135414 (SSRF via dépôt de snapshots)](https://aws.amazon.com/security/security-bulletins/rss/2026-201-aws/)

- **Pitch rapide :** **Fait :** Le bulletin 2026-201-AWS (24/11/2026) décrit CVE-2026-135414, une SSRF dans l’enregistrement des dépôts de snapshots d’Amazon OpenSearch Service permettant à un utilisateur doté des droits de gestion de snapshots de faire envoyer par les nœuds gérés des requêtes vers des destinations choisies ; AWS recommande de passer les domaines en service software R20260720 ou ultérieur. **Analyse :** Le vecteur passe par une permission d’administration courante (enregistrement de dépôt de snapshots) et non par une faille réseau, donc la portée dépend directement de la granularité des politiques d’accès au domaine. Inférence : le correctif datant de la version R20260720, les domaines dont les mises à jour du service software sont différées restent exposés plusieurs mois après sa disponibilité.
- **Utilité :** AWS ne force pas la mise à jour : la version du service software de chaque domaine doit être vérifiée et la fenêtre de mise à jour planifiée. Pour une plateforme de logs de type ELK sur OpenSearch Service, c’est aussi l’occasion de restreindre es:RegisterRepository et les rôles snapshot aux seuls comptes d’automatisation. Restent à qualifier : existence de domaines OpenSearch Service, version de service software et titulaires des droits de gestion des snapshots. Niveau : normal ; exposition locale : exposition inconnue (domaines OpenSearch Service et versions du service software non inventoriés). **Décision :** qualification par `plateforme observabilité (ELK/OpenSearch)`, réexamen le 11/12/2026 ; succès = Liste des domaines OpenSearch Service avec version du service software ; tous sont en R20260720 ou ultérieur et les droits d’enregistrement de dépôts de snapshots sont limités aux rôles d’automatisation au 11/12/2026.
- **Repères de comparaison :** Mise à jour service software R20260720 ; Restriction IAM de l’enregistrement des dépôts de snapshots ; Elasticsearch auto-géré sur EKS

## [ELB for Envoy — disponibilité générale](https://aws.amazon.com/about-aws/whats-new/2026/11/elastic-load-balancing-for-envoy-generally-available)

- **Pitch rapide :** **Fait :** Le 25/11/2026, AWS a rendu généralement disponible ELB for Envoy, un type de répartiteur ELB qui exécute des proxies Envoy open source sur des instances EC2 dédiées isolées par Nitro, applique automatiquement les correctifs Envoy et OS, accepte les configurations, extensions (Wasm, Lua, ext_proc) et plans de contrôle existants, et fournit un provider d’infrastructure distant pour Envoy Gateway sans réécriture des ressources Gateway API ; 14 régions au lancement. **Analyse :** Le service sépare pour la première fois le plan de données Envoy du cluster Kubernetes tout en gardant Envoy Gateway comme plan de contrôle, ce qui retire du cluster la charge de patching des proxies d’entrée. Inférence : le coût du verrouillage reste limité tant que la configuration reste exprimée en Gateway API et que les extensions sont portables (Wasm, ext_proc), mais l’isolation Nitro et le patching automatique n’ont pas d’équivalent auto-géré direct.
- **Utilité :** Pour une plateforme EKS qui opère déjà Envoy Gateway ou un contrôleur d’entrée Envoy, le provider d’infrastructure distant permet un essai sans réécrire les routes ; les CVE récentes des proxies d’entrée auto-gérés (NGINX HTTP/2) montrent la valeur d’un patching délégué. Limites : 14 régions au lancement, tarification spécifique à comparer à ALB et aux nœuds dédiés, maturité d’exploitation à observer. Restent à qualifier : contrôleur d’entrée utilisé sur EKS, usage de Gateway API, extensions Envoy personnalisées et régions cibles. Niveau : normal ; exposition locale : exposition inconnue (usage d’Envoy, d’Envoy Gateway ou d’un contrôleur d’entrée sur EKS non inventorié). **Décision :** qualification par `plateforme Kubernetes et réseau`, réexamen le 11/12/2026 ; succès = Contrôleur d’entrée et ressources Gateway API recensés par cluster EKS ; une décision documentée (adopter, essayer sur un cluster hors production ou écarter) avec comparaison de coût à ALB est prise au 11/12/2026.
- **Repères de comparaison :** Envoy Gateway auto-géré sur EKS ; AWS Load Balancer Controller (ALB) ; GKE Gateway controller

### Pitch détaillé

Seconde lecture : le service n’est pas un nouveau contrôleur Kubernetes mais un fournisseur d’infrastructure pour Envoy Gateway, ce qui confirme Gateway API comme contrat stable entre plan de contrôle et plan de données managé.

## [AWS WAF AI Security et API Portal — découverte et protection des endpoints LLM, MCP et A2A](https://aws.amazon.com/about-aws/whats-new/2026/11/waf-ai-endpoint-discovery-protection/)

- **Pitch rapide :** **Fait :** Le 23/11/2026, AWS a lancé API Gateway API Portal, qui inventorie depuis les journaux et configurations AWS les API et endpoints IA (LLM, MCP, A2A) derrière API Gateway, ALB et CloudFront d’une Organization, et le groupe de règles AWS WAF AI Security, qui bloque les messages MCP/A2A malformés et peut appeler Bedrock Guardrails pour détecter injection de prompt, jailbreak et fuite de données sensibles, avec facturation additionnelle. **Analyse :** API Portal traite un serveur MCP public non déclaré comme une shadow API, ce qui fait entrer les endpoints d’agents dans la gouvernance API classique (propriétaire, authentification, throttling). Inférence : l’inspection de contenu repose sur un appel Bedrock Guardrails par requête, donc elle ajoute latence et coût variable et doit être réservée aux endpoints exposés à des entrées non fiables.
- **Utilité :** La découverte ne demande ni agent ni transfert de journaux et couvre API Gateway, ALB et CloudFront, mais pas les endpoints exposés directement par un NLB ou un Ingress hors de ces services. AI Security n’est disponible que dans sept régions, sans Francfort ni Irlande. Restent à qualifier : endpoints LLM/MCP/A2A exposés, présence de WAF sur les distributions et répartiteurs concernés, régions et budget d’inspection. Niveau : normal ; exposition locale : exposition inconnue (serveurs MCP/A2A exposés et usage de WAF non inventoriés). **Décision :** qualification par `sécurité plateforme`, réexamen le 11/12/2026 ; succès = API Portal activé en lecture sur l’Organization ou décision motivée de ne pas le faire ; la liste des endpoints LLM/MCP/A2A exposés avec leur protection est établie au 11/12/2026.
- **Repères de comparaison :** Agent gateway auto-géré (agentgateway, kgateway) ; Règles WAF personnalisées sans inspection de contenu ; Bedrock Guardrails appelé dans l’application

## [BigQuery Storage API v1beta1 — arrêt le 31/08/2027](https://docs.cloud.google.com/release-notes#November_25_2026)

- **Pitch rapide :** **Fait :** Le 25/11/2026, Google a déprécié l’API BigQuery Storage v1beta1 ; depuis le 20/11/2026 son accès est restreint aux projets l’ayant utilisée entre le 01/03 et le 31/08/2026, et elle sera arrêtée le 31/08/2027 avec des erreurs NOT_FOUND, la migration vers la v1 rétrocompatible passant par la mise à jour des pilotes JDBC/ODBC et des connecteurs Trino, Beam et Spark. **Analyse :** La rupture touche surtout des composants indirects (pilotes JDBC/ODBC, connecteurs Trino, Beam, Spark) qui choisissent l’API à la place des équipes. Inférence : la restriction du 20/11/2026 empêche déjà de nouveaux projets d’utiliser un connecteur ancien, ce qui peut faire échouer un nouveau pipeline avant l’arrêt définitif.
- **Utilité :** La v1 est rétrocompatible, donc la migration se réduit le plus souvent à une mise à jour des bibliothèques clientes et des connecteurs ; le risque est l’inventaire des versions embarquées dans les images et les jobs. Restent à qualifier : usage de BigQuery, connecteurs et pilotes de lecture utilisés et leurs versions. Niveau : normal ; exposition locale : exposition inconnue (usage de BigQuery et des connecteurs de lecture non inventorié). **Décision :** surveillance par `équipes données GCP`, réexamen le 27/12/2026 ; succès = Connecteurs et bibliothèques BigQuery recensés avec version ; ceux qui appellent encore v1beta1 sont identifiés et planifiés pour mise à jour au 27/12/2026.
- **Repères de comparaison :** BigQuery Storage API v1 ; Export vers Cloud Storage ; Lecture via l’API REST tabledata

## [CLI-Anything](https://github.com/HKUDS/CLI-Anything)

- **Pitch rapide :** **Fait :** Le dépôt HKUDS/CLI-Anything (Apache-2.0, environ 66 900 étoiles, release v0.4.0 du 25/06/2026, dernier push le 20/11/2026) génère des CLI Python à sortie JSON et des fichiers SKILL.md pour rendre des logiciels existants pilotables par des agents de code, avec un registre communautaire CLI-Hub installable par pip. **Analyse :** Le projet illustre un pattern qui gagne du terrain : exposer un outil aux agents via une CLI déterministe documentée par un SKILL.md plutôt que via un serveur MCP permanent. Inférence : ce choix simplifie le déploiement mais déplace la gouvernance vers les permissions du shell de l’agent et la provenance des paquets installés depuis un registre communautaire.
- **Utilité :** Pour une plateforme, l’intérêt est la méthode (CLI stable, sortie JSON, tests E2E) plus que le catalogue, centré sur des applications de bureau. Les harnais communautaires sont de qualité hétérogène et l’installation par pip depuis CLI-Hub pose une question de chaîne d’approvisionnement. Restent à qualifier : intérêt d’un pattern CLI + skill pour les outils internes (Terraform, kubectl, Vault) face aux serveurs MCP existants. Niveau : normal ; exposition locale : aucun déploiement local. **Décision :** surveillance par `outillage IA`, réexamen le 27/12/2026 ; succès = Critère de réexamen au 27/12/2026 — le projet publie une release postérieure à v0.4.0 ou documente une politique de vérification des harnais du registre.
- **Repères de comparaison :** Serveurs MCP ; Agent Skills (SKILL.md) avec CLI existantes ; OpenAPI exposé via une passerelle d’agents

## [openset-llm](https://github.com/opensetlabs/openset-llm)

- **Pitch rapide :** **Fait :** Le dépôt opensetlabs/openset-llm (MIT, créé le 13/11/2026, environ 2 100 étoiles, release v0.3.3 du 27/11/2026) fournit un moteur d’inférence CPU fondé sur un fork de llama.cpp qui sert Qwen3.8-27B en version ternaire (5,95 Go) dans 8 Go de RAM sur x86-64 AVX-512 ou AVX2, via une API compatible OpenAI ; l’éditeur annonce 17 à 20 tokens/s sur 8 vCPU. **Analyse :** Le projet combine un modèle quantifié en ternaire et des noyaux AVX-512 dédiés pour faire tenir un 27B dans la mémoire d’un nœud ordinaire. Inférence : si les mesures se confirment, un service d’inférence interne de taille moyenne deviendrait possible sur des nœuds CPU Kubernetes, mais la qualité dépend du modèle ternaire et non du moteur.
- **Utilité :** Projet de deux semaines, un seul modèle supporté, releases plusieurs fois par jour et chiffres publiés par l’éditeur seul : c’est un signal à suivre, pas un composant à déployer. La dépendance à AVX-512 rend les performances liées à la famille d’instances. Restent à qualifier : reproduction indépendante des mesures, élargissement à d’autres modèles et stabilité de l’API. Niveau : signal faible ; exposition locale : aucun déploiement local. **Décision :** surveillance par `architecture IA`, réexamen le 27/12/2026 ; succès = Critère de réexamen au 27/12/2026 — une mesure indépendante ou un second modèle supporté est publié, et le projet expose un mode serveur multi-requêtes documenté.
- **Repères de comparaison :** llama.cpp ; vLLM sur GPU ; Ollama

## Sujets écartés

- Hors capacité après classement déterministe (7 sujets publiés) : [AWS IAM — propagation d’identité de confiance pour la fédération et Roles Anywhere](https://aws.amazon.com/about-aws/whats-new/2026/11/aws-iam/) ; [Amazon Bedrock — programmes d’accès de confiance et revue humaine des contenus retenus](https://docs.aws.amazon.com/bedrock/latest/userguide/doc-history.html) ; [OpenAI GPT-6.2 — changements de comportement de la Responses API](https://developers.openai.com/api/docs/changelog) ; [Lambda durable functions — orchestration de MicroVMs (developer preview)](https://aws.amazon.com/about-aws/whats-new/2026/11/lambda-durable-microvm/).
- [Managed Service for Apache Spark sur GKE v2 (Private Preview)](https://docs.cloud.google.com/release-notes#November_27_2026) — impact architectural non démontré : Private Preview sur liste blanche, sans contrat ni disponibilité exploitable ; à reconsidérer en Preview publique ou GA.
- [GCP-2026-091 — VMware vCenter/ESXi (VMSA-2026-0011)](https://docs.cloud.google.com/support/bulletins#gcp-2026-091) — impact architectural non démontré : Hors stack déclarée (aucun usage VMware Engine) ; correctif fournisseur sans conséquence d’architecture pour Kubernetes ou les services managés suivis.
- [PHP — vulnérabilité critique du gestionnaire de sessions (App Engine, Cloud Run)](https://docs.cloud.google.com/support/bulletins) — impact architectural non démontré : Correctif de runtime hors stack déclarée (aucun usage PHP connu), appliqué automatiquement sur les runtimes managés avec mise à jour de l’image de base.
- [Claude Opus 4.8 — retrait du fast mode](https://platform.claude.com/docs/en/release-notes/overview) — changement non substantiel : Déjà rejeté au radar du 21/11 sans évolution depuis ; paramètre local d’un modèle sans usage déclaré.
- [Edge Microgateway 3.3.13 — adresse d’écoute par défaut modifiée](https://docs.cloud.google.com/release-notes#November_23_2026) — impact architectural non démontré : Produit Apigee Edge hors stack déclarée ; changement local de configuration sans contrat de plateforme modifié.
- [Claude Managed Agents auto-hébergé](https://platform.claude.com/docs/en/release-notes/overview) — changement non substantiel : Déjà examiné au radar du 21/11 ; aucune évolution de statut ou d’accès (toujours sur demande auprès de l’équipe commerciale).
- Exception quota OSS : 2 nouveau(x) projet(s) OSS éligible(s) pour 3 requis ; aucun candidat obligatoire, urgent ou de dépréciation n’a été évincé.
- Rendement : 11 éléments qualifiés sur 69 retenus par mots-clés, 42 titres seuls, 67 blocs de page et 46 dépôts de découverte (flux du 21/11 au 27/11, pages du 28/10 au 27/11) : 11 fiches compactes dont 2 nouveaux projets OSS (un par flux de découverte) et 6 rejets notables. Les flux aws-eks-lifecycle, gke-security-bulletins et vertex-ai-release-notes n’ont produit aucun élément ; la voie GCP n’a livré qu’une dépréciation retenue, les autres deltas GCP relevant de correctifs hors stack (PHP, VMware) ou de previews privées. Les lacunes datées des pages restent non parcourues.

## Sources consultées

- `aws-security-bulletins` — contrôle et qualification — [Amazon ECS MCP Server — CVE-2026-135614 (contournement de la rédaction)](https://aws.amazon.com/security/security-bulletins/rss/2026-200-aws/) — awslabs.ecs-mcp-server < 0.1.36 ; corrigé en 0.1.36 ; publié le 2026-11-24 ; effet inconnue ; consulté le 2026-11-27 ; Bulletin 2026-200-AWS : versions < 0.1.36 affectées, réglage par défaut concerné, vecteur par injection de prompt.
- `aws-security-bulletins` — contrôle et qualification — [Amazon OpenSearch Service — CVE-2026-135414 (SSRF via dépôt de snapshots)](https://aws.amazon.com/security/security-bulletins/rss/2026-201-aws/) — Amazon OpenSearch Service, service software antérieur à R20260720 ; publié le 2026-11-24 ; effet inconnue ; consulté le 2026-11-27 ; Bulletin 2026-201-AWS : versions antérieures à R20260720 affectées, mise à jour du domaine recommandée.
- `aws-whats-new` — contrôle et qualification — [ELB for Envoy — disponibilité générale](https://aws.amazon.com/about-aws/whats-new/2026/11/elastic-load-balancing-for-envoy-generally-available) — ELB for Envoy (GA, 14 régions dont Irlande, Francfort, Stockholm et Espagne) ; publié le 2026-11-25 ; effet 2026-11-25 ; consulté le 2026-11-27 ; Annonce GA : isolation Nitro, patching automatique des CVE, provider Envoy Gateway, extensions Wasm/Lua/ext_proc, 14 régions.
- `aws-whats-new` — contrôle et qualification — [AWS WAF AI Security et API Portal — découverte et protection des endpoints LLM, MCP et A2A](https://aws.amazon.com/about-aws/whats-new/2026/11/waf-ai-endpoint-discovery-protection/) — API Gateway API Portal (32 régions) ; AWS WAF AI Security managed rule group (GA, 7 régions dont Londres et Stockholm) ; publié le 2026-11-23 ; effet 2026-11-23 ; consulté le 2026-11-27 ; Annonce GA AI Security : reconnaissance protocolaire MCP/A2A, inspection via InvokeGuardrailsCheck, frais WAF et Bedrock séparés, 7 régions.
- `aws-whats-new` — contrôle et qualification — [AWS WAF AI Security et API Portal — découverte et protection des endpoints LLM, MCP et A2A](https://aws.amazon.com/about-aws/whats-new/2026/11/amazon-api-gateway-announces-api-portal/) — API Gateway API Portal (32 régions) ; AWS WAF AI Security managed rule group (GA, 7 régions dont Londres et Stockholm) ; publié le 2026-11-23 ; effet 2026-11-23 ; consulté le 2026-11-27 ; Annonce API Portal : inventaire sans agent à l’échelle de l’Organization, classement shadow/managed, évaluation de posture (authentification, throttling, WAF).
- `gcp-release-notes` — contrôle et qualification — [BigQuery Storage API v1beta1 — arrêt le 31/08/2027](https://docs.cloud.google.com/release-notes#November_25_2026) — BigQuery Storage API v1beta1 ; cible v1 (rétrocompatible) ; connecteurs JDBC/ODBC, Trino, Beam, Spark à mettre à jour ; publié le 2026-11-25 ; effet 2027-08-31 ; consulté le 2026-11-27 ; Section BigQuery « Deprecated » : jalons du 20/11/2026 et du 31/08/2027, liste des connecteurs à mettre à jour.
- `github-trending` — découverte et qualification — [CLI-Anything](https://github.com/HKUDS/CLI-Anything) — v0.4.0 (25/06/2026) ; activité continue (dernier push 20/11/2026) ; publié le 2026-06-25 ; effet inconnue ; consulté le 2026-11-27 ; Dépôt lu : licence Apache-2.0, release v0.4.0, registre CLI-Hub, skills unifiés, rapport technique arXiv.
- `trendshift` — découverte et qualification — [openset-llm](https://github.com/opensetlabs/openset-llm) — v0.3.3 (27/11/2026) ; dépôt créé le 13/11/2026 ; publié le 2026-11-27 ; effet inconnue ; consulté le 2026-11-27 ; Dépôt lu : licence MIT, création 13/11/2026, releases v0.3.1 à v0.3.3 le 27/11, prérequis CPU et mémoire, API compatible OpenAI, section de reproduction des mesures.
- `aws-bedrock-history`, `aws-eks-lifecycle`, `gke-release-notes`, `vertex-ai-release-notes`, `gcp-security-bulletins`, `gke-security-bulletins`, `gcp-deprecation-policy`, `openai-api-changelog`, `anthropic-release-notes`, `openai-api-deprecations` — contrôle — deltas lus dans le cache local le 2026-11-27 via le digest ; candidats retenus ou écartés listés ci-dessus.
- `github-trending` et `trendshift` — découverte — consultés le 2026-11-27.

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
qualification_sources:
- aws-whats-new
- aws-security-bulletins
- aws-bedrock-history
- gcp-release-notes
- gcp-security-bulletins
- gke-release-notes
- openai-api-changelog
- anthropic-release-notes
- github-trending
- trendshift
coverage:
- domain: AWS
  lane: releases_features
  sources:
  - aws-whats-new
  - aws-bedrock-history
  scope: Annonces AWS générales et historique Bedrock ; disponibilité fournisseur, pas exposition locale.
  checked_at: '2026-11-27T18:36:34+01:00'
  from: '2026-10-28'
  through: '2026-11-27'
  result: signal retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-10-27'
- domain: AWS
  lane: security
  sources:
  - aws-security-bulletins
  scope: Bulletins de sécurité AWS (services, SDK, agents, EKS) ; exposition locale inconnue.
  checked_at: '2026-11-27T18:36:34+01:00'
  from: '2026-11-21'
  through: '2026-11-27'
  result: signal retenu
  complete: true
  note: Delta 2026-11-21/2026-11-27 collecté par script ; lecture ciblée via le digest.
- domain: AWS
  lane: lifecycle_deprecations
  sources:
  - aws-eks-lifecycle
  - aws-bedrock-history
  scope: Historique documentaire EKS et Bedrock ; inventaire local des versions inconnu.
  checked_at: '2026-11-27T18:36:34+01:00'
  from: '2026-10-28'
  through: '2026-11-27'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-10-27'
- domain: AWS
  lane: availability_quotas_costs
  sources:
  - aws-whats-new
  - aws-bedrock-history
  scope: Régions, quotas et coûts AWS/Bedrock annoncés ; pas d’exposition locale.
  checked_at: '2026-11-27T18:36:34+01:00'
  from: '2026-10-28'
  through: '2026-11-27'
  result: signal retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-10-27'
- domain: GCP
  lane: releases_features
  sources:
  - gcp-release-notes
  - gke-release-notes
  - vertex-ai-release-notes
  scope: Notes de version Google Cloud agrégées, GKE et Vertex AI ; disponibilité fournisseur, pas exposition locale.
  checked_at: '2026-11-27T18:36:34+01:00'
  from: '2026-11-21'
  through: '2026-11-27'
  result: aucun changement retenu
  complete: true
  note: Delta 2026-11-21/2026-11-27 collecté par script ; lecture ciblée via le digest.
- domain: GCP
  lane: security
  sources:
  - gcp-security-bulletins
  - gke-security-bulletins
  scope: Bulletins de sécurité Google Cloud et GKE ; versions locales inconnues.
  checked_at: '2026-11-27T18:36:34+01:00'
  from: '2026-10-28'
  through: '2026-11-27'
  result: aucun changement retenu
  complete: false
  note: 'gcp-security-bulletins : lacune 2026-09-12/2026-10-27'
- domain: GCP
  lane: lifecycle_deprecations
  sources:
  - gcp-deprecation-policy
  - gke-release-notes
  - vertex-ai-release-notes
  scope: Politique de dépréciation, changements de comportement GKE/Vertex AI et sections Breaking/Deprecated GCP.
  checked_at: '2026-11-27T18:36:34+01:00'
  from: '2026-10-28'
  through: '2026-11-27'
  result: signal retenu
  complete: false
  note: 'gcp-deprecation-policy : lacune 2026-09-12/2026-10-27'
- domain: GCP
  lane: availability_quotas_costs
  sources:
  - gcp-release-notes
  - vertex-ai-release-notes
  scope: Disponibilités régionales, machines et modèles GCP/Vertex AI ; pas d’exposition locale.
  checked_at: '2026-11-27T18:36:34+01:00'
  from: '2026-11-21'
  through: '2026-11-27'
  result: aucun changement retenu
  complete: true
  note: Delta 2026-11-21/2026-11-27 collecté par script ; lecture ciblée via le digest.
- domain: IA
  lane: releases_features
  sources:
  - aws-bedrock-history
  - vertex-ai-release-notes
  - openai-api-changelog
  - anthropic-release-notes
  scope: Changelogs OpenAI, Anthropic, Bedrock et Vertex AI ; disponibilité fournisseur, usage local inconnu.
  checked_at: '2026-11-27T18:36:34+01:00'
  from: '2026-10-28'
  through: '2026-11-27'
  result: signal retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-10-27 ; openai-api-changelog : lacune 2026-09-12/2026-10-27 ; anthropic-release-notes : lacune 2026-09-12/2026-10-27'
- domain: IA
  lane: security
  sources:
  - aws-security-bulletins
  - gcp-security-bulletins
  scope: Bulletins AWS et GCP touchant SDK, serveurs MCP et agents ; exposition locale inconnue.
  checked_at: '2026-11-27T18:36:34+01:00'
  from: '2026-10-28'
  through: '2026-11-27'
  result: signal retenu
  complete: false
  note: 'gcp-security-bulletins : lacune 2026-09-12/2026-10-27'
- domain: IA
  lane: lifecycle_deprecations
  sources:
  - aws-bedrock-history
  - vertex-ai-release-notes
  - openai-api-deprecations
  - anthropic-release-notes
  scope: Dépréciations de modèles et de versions d’API OpenAI, Anthropic, Bedrock et Vertex AI.
  checked_at: '2026-11-27T18:36:34+01:00'
  from: '2026-10-28'
  through: '2026-11-27'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-10-27 ; openai-api-deprecations : lacune 2026-09-12/2026-10-27 ; anthropic-release-notes : lacune 2026-09-12/2026-10-27'
- domain: IA
  lane: availability_quotas_costs
  sources:
  - aws-bedrock-history
  - vertex-ai-release-notes
  - openai-api-changelog
  - anthropic-release-notes
  scope: Canaux d’accès, régions, quotas et coûts des API IA.
  checked_at: '2026-11-27T18:36:34+01:00'
  from: '2026-10-28'
  through: '2026-11-27'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-10-27 ; openai-api-changelog : lacune 2026-09-12/2026-10-27 ; anthropic-release-notes : lacune 2026-09-12/2026-10-27'
```

## Sources en échec

- `aws-bedrock-history` — `2026-09-07/2026-10-27` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `gcp-security-bulletins` — `2026-09-12/2026-10-27` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `gcp-deprecation-policy` — `2026-09-12/2026-10-27` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `openai-api-changelog` — `2026-09-12/2026-10-27` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `openai-api-deprecations` — `2026-09-12/2026-10-27` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `anthropic-release-notes` — `2026-09-12/2026-10-27` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
