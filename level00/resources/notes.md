# level00 — flag embarqué dans un binaire lisible

## Flag
f2av5il02puano7naaf6adaf3a

## Contexte
- Binaire SUID appartenant à flag00 : /opt/snowcrash/level00/hiro
- Permissions : -rwsr-x--- flag00 level00
  → le groupe `level00` a le droit de LECTURE sur le binaire.

## Méthode
1. Reconnaissance :
   - find / -user flag00 2>/dev/null        → /opt/snowcrash/level00/hiro
   - find / -perm -4000 2>/dev/null          → hiro est SUID
2. hiro lance un faux shell restreint (run_restricted_shell) qui bloque
   la lecture du flag → fausse piste / décor.
3. Vraie faille : le flag est stocké EN CLAIR dans le binaire
   (section .flag_data). Comme hiro est lisible par le groupe level00 :
   - strings /opt/snowcrash/level00/hiro
   → révèle la chaîne : f2av5il02puano7naaf6adaf3a
4. Vérification : cette chaîne est le mot de passe SSH de level01. ✅

## Leçon de sécurité
Ne jamais stocker un secret en clair dans un binaire, surtout s'il est
lisible par d'autres utilisateurs. Un binaire n'est pas une boîte noire.
