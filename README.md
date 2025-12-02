# SQL Lekérdezések Értékelése Pythonban

**Szakdolgozat melléklet - Budapesti Corvinus Egyetem, 2025** *Szerző: Mikite Márton* *Témavezető: Sarró-Oláh Bernadett*

---

## A Projektről

Ez a repository a **"SQL lekérdezések értékelése Pythonban – LLM-ek és prompt stratégiák SQL query generálási képességeinek összehasonlítása"** című szakdolgozathoz készült szoftveres melléklet.

A projekt célja egy olyan automatizált, adatvezérelt kiértékelő keretrendszer (pipeline) megalkotása volt, amely objektív mérőszámok alapján képes minősíteni és összehasonlítani különböző SQL lekérdezéseket. A dolgozat keretében a rendszert demonstrációs céllal nagy nyelvi modellek (GPT-4, Gemini, Claude 3) és különböző prompt stratégiák (Basic, Chain-of-Thought, Persona, stb.) vizsgálatára alkalmaztam.

A keretrendszer univerzális: nemcsak LLM-ek, hanem bármilyen SQL lekérdezés (pl. hallgatói megoldások) automatikus, referenciához mért kiértékelésére alkalmas.

## Főbb Funkciók

* **Automatizált Pipeline:** Teljes folyamat a fájlok beolvasásától az eredmények vizualizációjáig (`main.py`).
* **Szemantikai Helyességvizsgálat:** Hash-alapú összehasonlítás, amely sorrendfüggetlenül vizsgálja, hogy a lekérdezés eredményhalmaza megegyezik-e a referenciával (nem sima szöveges egyezést néz).
* **Részletes Metrikák:**
    * **Futási idő (Runtime):** Teljesítmény mérése ezredmásodpercben.
    * **Pontosság (Accuracy):** Eredményhalmaz egyezése a Gold Standarddal.
    * **Olvashatóság & Komplexitás:** Kódsorok száma, nesting depth, join-ok száma.
* **Adatvezérelt Elemzés:** ElasticNet regresszió alkalmazása a legfontosabb magyarázóváltozók (feature importance) meghatározására.
* **Eredmények:** Automatizált Excel táblázatok és Word dokumentumba ágyazott vizualizációk generálása (`results/...`).
