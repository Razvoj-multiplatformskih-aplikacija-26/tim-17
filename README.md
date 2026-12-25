# Jobly

Informacioni sistem za omladinsku i studentsku zadrugu. Studenti preko mobilne aplikacije pretražuju privremene poslove i šalju prijave, a poslodavci i referenti zadruge u backoffice aplikaciji pregledaju kandidate i vode njihove prijave kroz stanja. Otvoreni poslovi su javno dostupni na vebu.

## Tim

| Ime i prezime | Broj indeksa | GitHub nalog |
| --- | --- | --- |
| Nikola Vasiljević | 68/24SI | [@nikola-vasiljevic04](https://github.com/nikola-vasiljevic04) |
| Vojislav Popović | 121/24SI | [@wojo16](https://github.com/wojo16) |

## Zahtevi za temu

1. **Uloge.** Sistem koriste studenti i osoblje (poslodavci i referenti zadruge), sa različitim ovlašćenjima: student šalje prijave i povlači samo svoje, a osoblje vidi sve prijave i prihvata, odbija i završava ih. Ovlašćenja su u domenu, u `AccessPolicy`.
2. **Stanja.** Glavni pojam je *prijava na posao*. Prolazi kroz pet stanja: na čekanju (poslata), prihvaćena (student je odabran), odbijena, završena (posao je odrađen i isplaćen) i povučena (student je odustao). Povlačenje menja stanje prijave, zapis se ne briše. Dozvoljeni prelazi (`canTransition`):
   * na čekanju → prihvaćena, odbijena ili povučena
   * prihvaćena → završena, odbijena ili povučena
   * odbijena, završena i povučena su krajnja stanja
3. **Pravila.** Pravila su funkcije u paketu `domain` koje vraćaju uspeh ili grešku kao tip; klijenti ih samo pozivaju i biraju tekst poruke.
   * Motivaciono pismo uz prijavu ima od 20 do 500 znakova (`MotivationLetter.parse`).
   * Student može imati najviše 5 aktivnih prijava, na čekanju ili prihvaćenih, u isto vreme (`canApply`).
   * Student se na isti oglas prijavljuje samo jednom; ponovo može tek kada povuče prijavu (`canApply`).
   * Na zatvoren oglas nije moguće prijaviti se (`canApply`).
   * Svaki oglas ima tačan broj traženih radnika. Slobodna mesta su broj traženih radnika umanjen za broj prihvaćenih i završenih prijava (`remainingSlots`); kada mesta nema, nije moguće ni prijaviti se ni prihvatiti novog kandidata. Ovo pravilo zavisi od prijava drugih studenata, pa konačnu odluku donosi server, koji odbija prijavu ako se u međuvremenu poslednje mesto popunilo.
4. **Rad bez mreže.** Student može bez internet konekcije da povuče svoju prijavu u mobilnoj aplikaciji, a izmena se šalje serveru čim se veza vrati.
5. **Posao za osoblje.** Poslodavci i referenti na velikom ekranu u tabeli i kanban prikazu uporedo pregledaju veliki broj prijava za različite oglase i masovno menjaju njihove statuse, uz rad tastaturom.
6. **Javni sadržaj.** Osnovni podaci o otvorenim poslovima (naziv pozicije, grad i satnica) prikazuju se na javnom vebu bez prijave, pa ih pronalaze i pretraživači.

## Delovi sistema

| Deo | Korisnici | Tehnologija | Platforme |
| --- | --- | --- | --- |
| Mobilna aplikacija | studenti, i bez mreže | Flutter, SQLite (drift) | Android |
| Backoffice | poslodavci, referenti | Flutter | Windows, veb |
| Javni veb | svi posetioci | Jaspr, stranice pravi server | pregledač |
| Server | ostali delovi sistema | KT2 | — |
| Domenski paket | svi delovi sistema | Dart | sve |

Svi delovi koriste isti domenski paket, u kome su model i pravila. Server čuva podatke i ponovo proverava svako pravilo pre upisa.

```mermaid
flowchart LR
  M[Mobilna aplikacija] --> S[Server]
  B[Backoffice] --> S
  W[Javni veb] --> S
  S --> DB[(PostgreSQL)]
```

## Stanje projekta

Urađena je kontrolna tačka KT3: mobilna aplikacija radi i bez mreže. Prijave studenta i oglasi čuvaju se u lokalnoj bazi (SQLite, drift), povlačenje prijave bez mreže ide u trajni red i šalje se samo kada se veza vrati, sa ključem operacije koji server pamti, a na prihvaćenoj prijavi sopstveni plugin upisuje smenu u kalendar telefona. Backoffice i server rade kao u KT2: backoffice samo uz mrežu, a server čuva podatke u PostgreSQL-u i pre svakog upisa proverava ista pravila iz domenskog paketa.

## Pokretanje

Potrebni su Docker (Docker Desktop na Windows-u) i Flutter 3.47.6.

### Baza i server

Iz korena repozitorijuma:

```sh
cp .env.example .env    # Windows: copy .env.example .env
docker compose up -d
```

`compose.yaml` podiže tri servisa, a četvrti na zahtev:

| Servis | Šta radi | Adresa |
| --- | --- | --- |
| `db` | PostgreSQL 17 | `127.0.0.1:5436` |
| `migrate` | dbmate primeni migracije iz `apps/server/migrations`, pa izlazi | — |
| `server` | server u Dartu na Relic-u 1.2.0, slika iz `apps/server/Dockerfile` | http://localhost:8080 |
| `adminer` | baza u pregledaču, samo uz `--profile tools` | http://127.0.0.1:8082 |

Lozinka baze, `DEMO_PASSWORD`, `JWT_SECRET`, trajanje prijave (`SESSION_TTL_MINUTES`) i portovi su u `.env`, koji nije u git-u. Kada je baza prazna, server upisuje početne podatke: 12 oglasa, 45 prijava u svih pet stanja i demo naloge. Lozinke su u bazi samo kao Argon2id heš.

Provera: `docker compose ps -a` (servis `migrate` je `Exited (0)`) i `curl localhost:8080/health` (odgovor `ok`; u PowerShell-u `curl.exe`).

| Komanda | Šta radi |
| --- | --- |
| `docker compose logs server` | ispis servera; `logs migrate` za migracije |
| `docker compose up -d --build server` | nova slika servera posle izmene u `apps/server` ili u paketima |
| `docker compose stop server` | zaustavlja server, za prikaz „Nema veze sa serverom.” u aplikacijama |
| `docker compose down` | gasi sistem, podaci ostaju |
| `docker compose down -v` | gasi sistem i briše bazu; sledeći `up -d` kreće od početnih podataka |
| `docker compose --profile tools up -d adminer` | Adminer na http://127.0.0.1:8082, prijava ide sama |

Testovi servera traže pokrenutu bazu i rade nad posebnom bazom `jobly_test`: u `apps/server` pokrenuti `dart test`.

### Aplikacije

Aplikacije rade nad serverom i nalaze ga bez izmene koda: Android emulator na `10.0.2.2:8080`, desktop i pregledač na `localhost:8080`. Drugu adresu zadaje `--dart-define=SERVER_URL=http://<adresa>:8080`. Pregledač sme da zove server samo sa adrese iz `CORS_ORIGINS` u `.env`, zato se backoffice u pregledaču pokreće na portu 8081. Javni veb radi na portu 8084. Ko već ima `.env` od ranije, treba da mu `CORS_ORIGINS` izjednači sa vrednošću iz `.env.example`, pa da pokrene `docker compose up -d server`.

Svaka aplikacija u svom terminalu, iz korena repozitorijuma:

```sh
cd apps/mobile
flutter run
```

```sh
cd apps/backoffice
flutter run -d windows    # ili -d chrome --web-port 8081
```

Mobilna aplikacija se za prikaz plugina na platformi bez implementacije pokreće i na Windows-u: `flutter run -d windows` u `apps/mobile`.

Generisani fajlovi (`apps/mobile/lib/data/local/local_database.g.dart` i izlaz Pigeon-a u `plugins/shift_calendar`) su u git-u, pa čist klon radi bez generisanja. Posle izmene tabela lokalne baze: `dart run build_runner build -d` u `apps/mobile`; posle izmene Pigeon definicije: `dart run pigeon --input pigeons/shift_calendar_api.dart` u `plugins/shift_calendar`.

Za `-d windows` je potreban uključen Developer Mode u podešavanjima Windows-a (`start ms-settings:developers`), zbog dodataka sa nativnim kodom.

### Javni veb

Javni veb je Jaspr aplikacija u `apps/public_web`. Stranice pravi njen server pri svakom zahtevu (`mode: server`), pa je ceo tekst u HTML-u i bez JavaScript-a. Jaspr alat se instalira jednom:

```sh
dart pub global activate jaspr_cli 0.23.5
```

Build i pokretanje na Windows-u, iz `apps/public_web`:

```powershell
dart pub global run jaspr_cli:jaspr build
```

```powershell
$env:PORT=8084; .\build\jaspr\app.exe
```

Na macOS-u i Linux-u: `PORT=8084 ./build/jaspr/app`. Stranice su na http://localhost:8084. Bez `PORT` server uzima 8080, a to je port API servera. Za razvoj: `dart pub global run jaspr_cli:jaspr serve`, takođe na portu 8084.

Nepostojeća adresa daje stranicu „Stranica nije pronađena” sa statusom 404 i linkom ka `/poslovi`. Boje, razmaci i tipografija su CSS promenljive napravljene iz `packages/design_tokens`, a svetlu ili tamnu šemu bira podešavanje sistema.

Fajl `lib/main.server.options.dart` je generisan i nalazi se u git-u; osvežava ga `jaspr build` ili `jaspr serve`.

### Demo nalozi

Lozinka za sve naloge je vrednost `DEMO_PASSWORD` iz `.env` (u `.env.example` je `jobly-demo`).

| Nalog | Uloga | Aplikacija |
| --- | --- | --- |
| `student1`, `student2` | student | mobilna |
| `referent1` | referent zadruge | backoffice |
| `poslodavac1` | poslodavac | backoffice |

`student1` ima prijave u svih pet stanja. Mobilna aplikacija prima samo studente, a backoffice samo osoblje i studentu kaže „Backoffice je za osoblje zadruge.”.

### Prijava

Prijava ostaje posle ponovnog pokretanja i osvežavanja stranice, ističe posle `SESSION_TTL_MINUTES` minuta i briše se odjavom. Kada istekne, aplikacija kaže „Prijava je istekla. Prijavite se ponovo.” i vraća na prijavu. Mobilna aplikacija čuva token u Android Keystore-u, a backoffice na Windows-u u Credential Manager-u (`flutter_secure_storage`, iza porta `TokenStore`). Backoffice u pregledaču ne čuva token: server mu postavlja httpOnly kolačić. Lozinka se na uređaju ne čuva.

Za proveru isteka: `SESSION_TTL_MINUTES=1` u `.env`, pa `docker compose up -d server`.

### Javni oglasi

Lista oglasa i jedan oglas čitaju se bez prijave, jer ih prikazuje i javni veb. Sve ostalo (prijave, kandidati, promene stanja) i dalje traži prijavu.

```powershell
curl.exe -s localhost:8080/api/v1/jobs/job-1
```

```powershell
curl.exe -s localhost:8080/api/v1/applications
```

Prvi poziv vraća oglas, a drugi `401` sa kodom `sign-in-required`. Oglas koji ne postoji daje `404` sa kodom `not-found`.

### Poziv mimo aplikacije

Server proverava ista pravila i prava kao klijenti i vraća isti kôd greške. Primeri za PowerShell:

```powershell
$t = (curl.exe -s -X POST localhost:8080/api/v1/sessions -H "Content-Type: application/json" -d '{\"username\":\"student1\",\"password\":\"jobly-demo\"}' | ConvertFrom-Json).token
```

```powershell
curl.exe -s -X POST localhost:8080/api/v1/applications -H "Authorization: Bearer $t" -H "Content-Type: application/json" -d '{\"jobId\":\"job-12\",\"letter\":\"Prekratko\"}'
```

Odgovor je `422` sa kodom `letter-too-short` i granicom `min: 20`, iz istog pravila kao u aplikaciji.

```powershell
curl.exe -s -X POST localhost:8080/api/v1/applications/status-changes -H "Authorization: Bearer $t" -H "Content-Type: application/json" -d '{\"ids\":[\"app-1\"],\"to\":\"accepted\"}'
```

Student ne sme da prihvata prijave: `403` sa kodom `not-allowed`. Isto važi za povlačenje tuđe prijave (`POST /api/v1/applications/<id>/withdrawal` sa tuđim `id`).

Isti zahtev dvaput sa istim ključem daje isti odgovor i jedan efekat u bazi:

```powershell
curl.exe -s -X POST localhost:8080/api/v1/applications/app-1/withdrawal -H "Authorization: Bearer $t" -H "Idempotency-Key: demo-1"
```

Drugi poziv iste komande vraća sačuvan odgovor. Isti ključ uz povlačenje druge prijave (`app-2`) daje `422` sa kodom `idempotency-key-reused`.

### Provera rada bez mreže

Mreža se prekida avionskim režimom ili isključivanjem Wi-Fi-ja na emulatoru, ili zaustavljanjem servera (`docker compose stop server`, a `docker compose start server` ga vraća).

1. **Prekid veze i osvežavanje.** Prijavi se kao `student1`, otvori „Moje prijave”, pa prekini mrežu. Lista i detalj prijave ostaju, a traka na vrhu kaže „Nema veze sa serverom” i vreme poslednjih podataka. Povlačenje nadole ne briše podatke.
2. **Pokretanje bez mreže.** Ugasi aplikaciju i pokreni je bez mreže: otvara se prijavljen `student1` sa poslednjim podacima.
3. **Povlačenje bez mreže, tačno jednom.** Bez mreže povuci prijavu na čekanju: odmah je povučena, uz oznaku „Čeka slanje”. Ugasi aplikaciju, vrati mrežu i pokreni je: povlačenje stiže samo, oznaka nestaje, a u backoffice-u je prijava povučena jednom.
4. **Sukob.** Bez mreže na telefonu povuci prijavu, a u backoffice-u (`referent1`) istu prijavu odbij. Kada se veza vrati, telefon prikazuje odbijenu prijavu i poruku da povlačenje nije primenjeno; backoffice posle osvežavanja prikazuje isto.
5. **Odjava i drugi korisnik.** Bez mreže povuci prijavu, pa se odjavi: aplikacija kaže da izmena čeka. Prijavi se kao `student2`: nema podataka ni izmena prvog studenta. Ponovo se prijavi kao `student1`: izmena se šalje.
6. **Plugin.** Na prihvaćenoj prijavi „Dodaj u kalendar” otvara kalendar sa smenom; na platformi bez implementacije dugme kaže da mogućnost nije dostupna.

### Paketi

| Paket | Sadržaj |
| --- | --- |
| `packages/domain` | model (oglas, prijava, korisnik), stanja i prelazi, pravila, ovlašćenja (`AccessPolicy`), filtriranje i sortiranje; čist Dart |
| `packages/use_cases` | portovi (`JobPostingRepository`, `ApplicationRepository`, `CandidateRepository`, `SessionRepository`, `ApplicationsFeed`, `WithdrawalSender`, `DeviceCalendar`) i slučajevi korišćenja koji primenjuju pravila i ovlašćenja |
| `packages/api_contract` | zahtevi, odgovori i greške na mreži (DTO, putanje, kodovi grešaka); ne uvozi domen, Flutter ni `dart:io` |
| `packages/api_mapping` | prevod između ugovora i domena u oba smera, i za greške; koriste ga klijenti i server |
| `packages/api_client` | zajednički HTTP klijent za obe aplikacije (`ApiClient`, `HttpJobBoard`, `HttpSessionRepository`); radi na VM-u i u pregledaču |
| `packages/blocs` | `SessionBloc`, `LoginFormBloc`, `JobsBloc`, `MyApplicationsBloc`, `ApplicationsBoardBloc` i `ShiftCalendarBloc`; `JobsBloc.forVisitors` učitava i filtrira oglase bez naloga; čist Dart |
| `packages/texts` | srpski tekstovi: poruke grešaka, natpisi za stanja i oglase, oblici množine, format datuma i satnice; čist Dart, pa ga koriste i Flutter aplikacije (kroz `packages/ui`) i javni veb |
| `packages/ui` | tema, font Inter, zajednički widgeti i ekran za prijavu |
| `packages/design_tokens` | boje, razmaci i tipografija |
| `plugins/shift_calendar` | sopstveni plugin: Pigeon definicija, Kotlin za Android i Dart klasa „nije dostupno” za ostale platforme |

Ekrani i Bloc-ovi ne znaju odakle stižu podaci: `dependencies.dart` u svakoj aplikaciji pravi implementacije portova nad serverom (`server`) ili lažne u memoriji (`fake`, za widget testove). U mobilnoj aplikaciji `server` stavlja lokalnu bazu ispred servera (`LocalFirstApplications`, `LocalFirstSessions`), a kalendar je adapter nad pluginom (`PluginDeviceCalendar`).

### Mobilna aplikacija

Posle prijave studenta oglasi se filtriraju i sortiraju, otvaraju na posebnom ekranu (`/jobs/:id`), a prijava se šalje kroz formu sa motivacionim pismom (`/jobs/:id/apply`). U „Mojim prijavama” su sve prijave po stanjima, a na detalju prijave (`/applications/:id`) prijava se povlači uz potvrdu, a prihvaćena se dodaje u kalendar. Oba ekrana čitaju iz lokalne baze i na vrhu imaju traku sa stanjem veze. Povlačenjem nadole, i na svakih 30 sekundi, lista se osvežava sa servera. Odjava je u gornjoj traci.

### Backoffice

Tabela i kanban sa svim prijavama, bočni panel sa detaljem, pretraga i filteri po stanju i oglasu, masovna promena statusa. Ispod 900 px širine prikazuje se lista, a izbor ostaje. Prijavljeni korisnik i odjava su u traci sa strane. Prečice: strelice ili J/K za kretanje, P prihvati, O odbij, Z završi, Space označi, Ctrl+A označi sve, Esc poništi, 1/2 tabela/kanban, Ctrl+F ili / pretraga, R osveži sa servera, ? pregled prečica.

### Odluke za KT2

* **Pravilo koje zavisi od drugih korisnika:** ograničen broj mesta na oglasu (`remainingSlots`). Konačno ga čuva server: prihvatanje radi u transakciji koja zaključava red oglasa (`SELECT ... FOR UPDATE`), pa od dva istovremena prihvatanja poslednjeg mesta prolazi samo jedno. Pravilo „jedna prijava po oglasu, osim povučenih” dodatno čuva delimični jedinstveni indeks u bazi.
* **Zakasneli klijent:** dobija grešku `no-slots-left` (ili `invalid-transition` ako je prijavu u međuvremenu promenio neko drugi), vidi istu poruku kao kada pravilo proveri sam klijent i ponovo učitava podatke.
* **Vidljivost:** oglase vide svi, i bez naloga; student vidi samo svoje prijave, osoblje vidi sve prijave sa podacima kandidata.
* **Na mreži:** satnica je ceo broj dinara, vreme je trenutak u ISO 8601 (UTC), stanja su engleske reči (`pending`, `accepted`...).
* **Tuđa promena:** klijent je vidi posle osvežavanja (povlačenje nadole u mobilnoj, R ili dugme „Osveži” u backoffice-u).
* **Pregledač:** CORS dozvoljava samo adrese iz `CORS_ORIGINS` (backoffice i javni veb), a sesija u pregledaču ide kroz httpOnly kolačić umesto tokena u skladištu.
* **Spoljni servis:** obaveštenja kandidatima šalje samo server, iza porta `NotificationSender`; za KT2 je implementacija koja samo ispisuje u log.

## Rad bez mreže (KT3)

### Koji klijent radi bez mreže i zašto

Bez mreže radi **mobilna aplikacija za studente**.

* **Čiji posao staje.** Studentski poslovi se rade na terenu: u magacinima i hladnjačama, na festivalima i sajmovima, u dostavi i na promocijama po tržnim centrima. Tu signala često nema ili je slab, ceo radni dan (smena traje od 4 do 12 sati), a na festivalima i vikend poslovima i po nekoliko dana.
* **Šta student tada mora da vidi.** Svoje prijave i njihova stanja, a za prihvaćene smene grad, vreme početka, trajanje smene, poslodavca i satnicu. Bez toga ne zna gde i kada treba da bude.
* **Šta student tada mora da uradi.** Da povuče prijavu kada ne može da dođe. Što ranije povlačenje stigne, ranije se oslobađa mesto za drugog studenta, zato se povlačenje beleži odmah i šalje čim se veza vrati.
* **Koliko uređaja menja iste podatke.** Prijave jednog studenta menja njegov telefon (ponekad i drugi uređaj sa istim nalogom) i referenti zadruge iz backoffice-a. Sukob zato nastaje između studenta i referenta, ne između više studenata.
* **Zašto nije izabran backoffice.** Referenti rade u kancelariji zadruge, uz stalnu vezu, a backoffice u pregledaču ionako radi samo uz mrežu. Najvažnija akcija referenta, prihvatanje kandidata, zauzima mesto na oglasu, a o poslednjem mestu odlučuje server: prihvatanje bez mreže bi samo odložilo odbijanje. Više referenata menja iste prijave, pa bi rad bez mreže tamo stvarao mnogo više sukoba nego kod studenta, koji menja samo svoje prijave.

Da je izabran backoffice, lokalna baza i red operacija bi bili u `apps/backoffice` (desktop), red bi slao promene statusa umesto povlačenja, a mobilna aplikacija bi ostala samo uz mrežu, kao sada backoffice. Portovi, Bloc-ovi i serverski deo (ključ operacije, pravilo sukoba) ostali bi isti.

### Šta radi bez mreže, a šta namerno ne

| Ekran ili akcija | Bez mreže |
| --- | --- |
| Moje prijave (`/applications`) | radi, čita samo iz lokalne baze |
| Detalj prijave sa podacima oglasa (`/applications/:id`) | radi, čita samo iz lokalne baze |
| Povlačenje prijave | radi, ide u red operacija |
| Lista i detalj oglasa | prikazuju poslednje učitane oglase, samo za čitanje |
| Prijava na oglas | ne radi: dugme je onemogućeno uz poruku, jer o slobodnom mestu odlučuje server |
| Prijava na nalog (login) | ne radi: lozinku proverava server |

Ekrani koji rade bez mreže podatke dobijaju samo iz lokalne baze, kroz tok (`Stream`): odgovor servera se prvo upiše u bazu, a ekran se osveži jer se baza promenila. Na vrhu ekrana stalno piše stanje veze i vreme poslednjeg uspešnog osvežavanja (na primer „Povezano · osveženo u 14:32” ili „Nema veze sa serverom · podaci od 14:32”). Kada osvežavanje ne uspe, poslednji podaci ostaju na ekranu, uz razlog.

### Šta se čuva na uređaju

Lokalna baza je SQLite preko paketa `drift`, u mobilnoj aplikaciji, iza portova iz paketa `use_cases`. Zajednički paketi ostaju čist Dart.

* sve prijave prijavljenog studenta, sa podacima oglasa i vremenom poslednjeg osvežavanja;
* poslednja učitana lista oglasa;
* prijavljeni korisnik, da bi se aplikacija bez mreže otvorila sa njim (token je i dalje u Android Keystore-u);
* red operacija koje još nisu poslate ili ih je server odbio.

Podaci se čuvaju dok traje prijava: osvežavaju se pri pokretanju, povlačenjem nadole i po tajmeru dok je aplikacija otvorena.

### Odjava i istek prijave

* **Odjava**, i bez mreže, briše sa uređaja sve podatke te prijave (prijave, oglase, korisnika i token). Ostaju samo neposlate operacije, vezane za tog studenta. Ako ih ima, aplikacija pre odjave kaže koliko izmena čeka slanje i da će biti poslate kada se isti student ponovo prijavi. Bez mreže server ne sazna za odjavu, ali token je obrisan sa uređaja, a na serveru ističe sam.
* **Istek prijave** briše iste podatke kao odjava i vraća na prijavu sa porukom „Prijava je istekla. Prijavite se ponovo.”, uz broj izmena koje čekaju.
* **Drugi student na istom uređaju** vidi samo svoje podatke. Tuđe neposlate operacije ne vidi i one se nikada ne šalju u njegovo ime.

### Operacija bez mreže: povlačenje prijave

Povlačenje se upisuje u trajni red u lokalnoj bazi i ekran ga odmah prikazuje kao povučenu prijavu sa oznakom „Čeka slanje”. Pri upisu u red operacija dobija ključ (UUID), koji se šalje uz svaki pokušaj u zaglavlju `Idempotency-Key`. Red šalje sam, bez akcije korisnika, i nastavlja posle gašenja i ponovnog pokretanja aplikacije.

Server za ključ pamti otisak zahteva (metoda, putanja i telo) i odgovor, 24 sata:

* isti ključ i isti zahtev: vraća sačuvan odgovor i ne pravi novi efekat;
* isti ključ i drugi zahtev: odbija sa `422` i kodom `idempotency-key-reused`;
* isti ključ dok se prvi zahtev još obrađuje: `409` sa kodom `idempotency-key-in-use`.

Ključ se pamti po korisniku, pa isti ključ drugog korisnika nije isti zahtev. Isto povlačenje poslato dvaput sa različitim ključevima (na primer sa dva uređaja) je ista namera: drugi put server vraća povučenu prijavu, bez novog upisa (`sameIntent` u domenu).

Važi vreme kada je povlačenje stiglo na server. Vreme sa telefona se ne koristi, jer sat uređaja može biti pogrešan, a za oglas je važno kada je mesto stvarno oslobođeno.

### Pravilo ponavljanja

| Odgovor | Šta red radi |
| --- | --- |
| nema veze, isteklo vreme, `5xx`, `408`, `429`, `409` sa kodom `idempotency-key-in-use` | šalje ponovo posle 5 s, pa 15 s, 30 s i dalje na svakih 60 s |
| `2xx` | operacija je primenjena i izlazi iz reda |
| ostali `4xx`, na primer `409 invalid-transition`, `403 not-allowed`, `404 not-found` (server je odbio) | operacija izlazi iz reda kao odbijena, sa razlogom; ne šalje se ponovo |
| `401` (prijava je istekla) | red staje i čeka da se isti student ponovo prijavi; operacija ostaje u redu |

Red šalje odmah posle upisa, pri pokretanju aplikacije, kada se veza vrati (posle svakog uspešnog osvežavanja) i po tajmeru iz tabele dok u njemu ima operacija. Neuspelo osvežavanje ne ubrzava red: sledeći pokušaj čeka zakazano vreme. Prolazne greške ne zaustavljaju red trajno: staje tek kada server odgovori uspehom ili odbijanjem. Ponovno slanje istog povlačenja i posle 24 sata, kada server zaboravi ključ, ne pravi novi efekat, jer je povlačenje već povučene prijave ista namera (vidi ispod).

### Pravilo sukoba i odbijanja

O ishodu odlučuje server, prema stanju prijave **u trenutku kada operacija stigne**, istim pravilom prelaza iz domena (`canTransition`):

| Dok je student bez mreže povukao prijavu, referent je | Ishod |
| --- | --- |
| nije menjao prijavu | povlačenje važi |
| prihvatio prijavu | povlačenje važi (prihvaćena → povučena je dozvoljen prelaz), mesto se oslobađa |
| odbio ili završio prijavu | **server odbija povlačenje** (`invalid-transition`): odluka referenta važi, jer je odbijena ili završena prijava krajnje stanje, a završena znači da je posao odrađen i isplaćen |
| — (isti student je već povukao prijavu sa drugog uređaja) | **ista namera**: server vraća uspeh, bez novog efekta |

Odbačene mogućnosti: „poslednja izmena važi” bi dozvolila da povlačenje sa telefona poništi već završen i isplaćen posao; „korisnik bira” bi studentu dalo da preglasa odluku referenta, a to mu uloga ne dozvoljava.

Kada server odbije operaciju, ona izlazi iz reda, lokalna prijava se vraća na stanje sa servera, a student vidi poruku sa razlogom (na primer „Povlačenje nije primenjeno: prijava je u međuvremenu odbijena.”). Poruka je na listi „Moje prijave” i na detalju prijave i ostaje i posle gašenja aplikacije, dok je student ne potvrdi. Posle sinhronizacije telefon i backoffice prikazuju isto stanje. Serverski testovi pokrivaju sukob, istu nameru i ponovljen ključ.

### Greške

Poruka uvek razlikuje „Nema veze sa serverom.” od „Server je odbio izmenu.” i navodi razlog na srpskom, bez tehničkog teksta. Gde ima smisla, ekran nudi „Pokušaj ponovo”, i nijedan ekran ne ostaje u učitavanju bez kraja. Ekran pokazuje koje izmene još čekaju slanje i koje je server odbio. Backoffice radi samo uz mrežu: na desktopu i u pregledaču, kada veze nema, kaže „Nema veze sa serverom.”.

### Sopstveni plugin: smena u kalendaru

Na prihvaćenoj prijavi dugme „Dodaj u kalendar” upisuje smenu (naziv posla, poslodavac i grad, početak i kraj smene) u kalendar telefona. Plugin je poseban paket `plugins/shift_calendar`, član workspace-a:

* veza Darta i nativnog koda je definisana na jednom mestu, Pigeon definicijom u `plugins/shift_calendar/pigeons`;
* nativni kôd je u Kotlinu: otvara kalendar sa popunjenim događajem (`Intent.ACTION_INSERT` i `CalendarContract`), pa dozvola za kalendar nije potrebna;
* aplikacija koristi mogućnost kroz port iz paketa `use_cases`, a plugin je samo adapter;
* na platformi bez implementacije, i na telefonu bez aplikacije za kalendar, dugme kaže „Dodavanje u kalendar nije dostupno na ovom uređaju.”.

Mogućnost je izabrana jer student smenu koju je dobio mora da zapamti: kalendar ga podseća na nju i bez otvaranja Jobly-ja, i bez mreže.

### Testovi

```bash
dart format --output=none --set-exit-if-changed .
```

```bash
flutter analyze
```

U svakom paketu iz `packages` sa čistim Dartom i u `apps/public_web` pokreće se `dart test`, a u `packages/ui`, `plugins/shift_calendar` i aplikacijama `flutter test`. Testovi servera (`apps/server`, `dart test`) traže pokrenutu bazu.
