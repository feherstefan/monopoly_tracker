# Politica de confidențialitate Carnet

**Data intrării în vigoare:** 8 decembrie 2026
**Aplicația:** Carnet: Bancherul de joc (iOS, Android și versiunile web și desktop)
**Dezvoltator:** Stefan Feher („eu”)
**Contact:** stefanflorinf@gmail.com

## Pe scurt

Carnet nu colectează, nu încarcă, nu partajează și nu vinde date personale. Nu există conturi, reclame, statistici sau urmărire. Jocurile se salvează doar pe dispozitivul tău. Modul opțional „Jucați împreună” conectează direct telefoanele din același Wi-Fi, iar datele nu părăsesc niciodată rețeaua ta locală.

## 1. Ce salvează aplicația și unde

Când joci, Carnet salvează jocul ca să nu se piardă când închizi aplicația:

- numele jucătorilor pe care le scrii, soldurile, titlurile, împrumuturile și fiecare linie din carnet;
- setările jocului (modul, regulile de casă, suma de pornire) și limba aplicației.

Aceste date sunt păstrate **doar în spațiul de stocare local al aplicației, pe dispozitivul tău** (în versiunea web: în stocarea locală a browserului). Nu îmi sunt trimise mie și nici altcuiva. Rămân acolo până pornești un joc nou, ștergi datele aplicației sau o dezinstalezi. Numele jucătorilor nu trebuie să fie reale; merg și poreclele.

## 2. Ce colectez

Nimic. Carnet nu are:

- conturi sau autentificare;
- SDK-uri de statistici, raportare a erorilor, reclame sau atribuire și niciun alt SDK terț care colectează date;
- acces la identificatori de publicitate sau de dispozitiv, locație, contacte, poze, microfon sau cameră;
- servere. Nu operez niciun backend pentru Carnet.

## 3. Folosirea rețelei

**Joc pe un singur dispozitiv:** Carnet nu face nicio conexiune la rețea.

**„Jucați împreună” pe Wi-Fi-ul local (opțional):** dacă alegi să deschizi o masă (gazdă) sau să te alături uneia, dispozitivele din **aceeași rețea locală** vorbesc direct între ele:

- Telefonul-gazdă își anunță masa în rețeaua locală (Bonjour / mDNS, serviciul `_carnet._tcp`) și așteaptă conexiuni pe adresa sa IP locală. Celelalte telefoane o găsesc în apropiere sau se conectează cu adresa gazdei și un cod de cameră din 4 cifre.
- Ce se transmite: starea curentă a jocului (numele jucătorilor, solduri, titluri, liniile din carnet) și mutările jucătorilor.
- În Modul Românesc, cifrele ascunse ale unui jucător (de exemplu banii ascunși și riscul ANAF) nu apar pe telefoanele celorlalți jucători; telefonul-gazdă ține banca.
- Nu se trimite niciodată pe internet și nici către vreun server, al meu sau al altcuiva. Se oprește când gazda închide masa sau aplicația.
- Traficul local nu este criptat end-to-end. Folosește „Jucați împreună” în rețele de încredere, cum e Wi-Fi-ul de acasă, nu în hotspoturi publice. Oricine intră la masa ta vede jocul comun, așa că dă codul camerei doar celor de la masă.

**Permisiunile necesare.** Pe iOS, sistemul cere permisiunea **Rețea locală** prima dată când găzduiești sau te alături; o poți refuza sau dezactiva ulterior din Configurări > Confidențialitate și securitate > Rețea locală. Carnet funcționează și fără ea, pe un singur dispozitiv. Pe Android, aplicația declară permisiuni de rețea (`INTERNET`, necesară pentru orice socket, inclusiv local; `ACCESS_NETWORK_STATE`; `CHANGE_WIFI_MULTICAST_STATE`, necesară pentru găsirea meselor). Niciuna nu îmi dă acces la ceva.

## 4. Partajare și vânzare

Nu partajez, nu vând, nu închiriez și nu schimb date, pentru că nu am niciunele.

## 5. Magazinele de aplicații și găzduirea

Apple (App Store) și Google (Google Play) prelucrează date conform propriilor politici atunci când cauți, descarci sau actualizezi aplicații. Dacă ai ales în setările dispozitivului să trimiți diagnostice dezvoltatorilor, Apple sau Google îmi pot arăta în consolele lor statistici agregate și anonime despre erori și utilizare. Carnet nu adaugă nimic la acestea.

Dacă cumperi Carnet Plus, achiziția este gestionată în întregime de Apple sau Google: datele tale de plată și contul de magazin nu ajung niciodată la Carnet sau la mine. Magazinul îi spune aplicației doar că deții Carnet Plus, iar aplicația păstrează acest singur fapt în stocarea locală de pe dispozitivul tău, alături de o notă dacă jocul gratuit în Modul Românesc a fost jucat. Niciuna nu este trimisă nicăieri. Pe Android, Carnet întreabă Google Play la pornire dacă Plus a fost cumpărat înainte, ca o reinstalare să se deblocheze singură.

Dacă folosești o versiune web, site-ul care o servește poate păstra jurnale standard de server, conform politicii propriului furnizor de găzduire.

## 6. Confidențialitatea copiilor

Carnet nu se adresează copiilor sub 13 ani; clasificarea sa în magazine este 13+, pentru că Modul Românesc include un aparat de păcănele simulat, jucat cu bani din joc, și satiră despre șpagă și evaziune fiscală. Carnet nu colectează informații personale de la nimeni, inclusiv de la copii. Dacă ești părinte sau tutore și ai o întrebare, scrie-mi la adresa de mai jos.

## 7. Drepturile tale

Conform GDPR și legilor similare, ai dreptul de acces, rectificare, ștergere și portabilitate a datelor personale și dreptul de opoziție. Pentru că nu dețin date despre tine, nu am ce accesa sau șterge din partea mea. Datele de pe dispozitiv sunt complet sub controlul tău: pornește un joc nou, șterge stocarea aplicației sau dezinstalează Carnet ca să le ștergi. Poți depune și o plângere la autoritatea de protecție a datelor (în România, ANSPDCP, www.dataprotection.ro).

## 8. Modificări ale acestei politici

Dacă vreodată Carnet va trata datele altfel, voi actualiza această politică, voi schimba data intrării în vigoare de mai sus și voi descrie schimbarea în notele versiunii înainte ca ea să fie publicată.

## 9. Contact și asistență {#support}

Întrebări despre confidențialitate, erori sau ajutor cu aplicația: **Stefan Feher, stefanflorinf@gmail.com**. Citesc fiecare mesaj.
