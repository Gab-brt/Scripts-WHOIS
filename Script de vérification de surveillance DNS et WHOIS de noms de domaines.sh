#!/bin/bash

# Vérification de l'existence du fichier d'entrée
if [ ! -f domaines.txt ]; then
    echo "Erreur : fichier domaines.txt introuvable."
    exit 1
fi

# Fichier de sortie
> resultats_whois.txt

# Boucle sur chaque ligne du fichier
while read domaine; do
    # Ignore les lignes vides ou commentées
    if [[ -z "$domaine" || "$domaine" =~ ^# ]]; then
        continue
    fi

    echo -e "\n===============================" | tee -a resultats_whois.txt
    echo "### Domaine analysé : $domaine ###" | tee -a resultats_whois.txt

    # Extraction du domaine principal
    domaine_principal=$(echo "$domaine" | sed -E 's/.*\.([a-z0-9\-]+\.[a-z]{2,})$/\1/')

    # WHOIS
    infos=$(whois "$domaine_principal" 2>/dev/null)
    if [ "$(echo "$infos" | grep -c '[a-zA-Z0-9]')" -ge 5 ]; then
        echo "[WHOIS] Informations principales :" | tee -a resultats_whois.txt
        echo "$infos" | grep -Ei 'Creation Date|Registered On|Expiry Date|Registrar: |Name: |country:' | tee -a resultats_whois.txt
    else
        echo "Aucune information WHOIS trouvée pour $domaine_principal" | tee -a resultats_whois.txt
    fi

    # Enregistrements DNS
    echo -e "\n[DNS] Enregistrements A et NS pour $domaine_principal" | tee -a resultats_whois.txt
    dig +short "$domaine_principal" A | tee -a resultats_whois.txt
    dig +short "$domaine_principal" NS | tee -a resultats_whois.txt

    # Champ MX
    echo -e "\n[DNS] Champ MX pour $domaine_principal" | tee -a resultats_whois.txt
    dig +short "$domaine_principal" MX | tee -a resultats_whois.txt

    # Sous-domaine www
    echo -e "\n[TEST] Vérification de www.$domaine_principal" | tee -a resultats_whois.txt
    www_ip=$(dig +short "www.$domaine_principal" A)
    if [ -z "$www_ip" ]; then
        echo "Sous-domaine www non trouvé." | tee -a resultats_whois.txt
    else
        echo "www.$domaine_principal existe : $www_ip" | tee -a resultats_whois.txt
    fi

done < domaines.txt

echo -e "\n✅ Analyse terminée. Résultats dans resultats_whois.txt"
