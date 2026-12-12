import Foundation

/// Tell ATHLE reads what athletes really type (owner, 2026-12-08: "it should be able to detect everything with
/// misspelling"): typos ("tomorow", "sholder", "torunament"), chat spelling ("tmrw", "prac", "cant"), German
/// typed without umlauts ("muede", "pruefung"), stretched words ("soooo tired") and number words ("two days").
/// Runs before `TellParser` reads a sentence, on the phone, Foundation only (the harness tests it).
///
/// It only ever corrects towards a word the parser knows, never a word that is already a real word it keeps a
/// list of (so "tried" never becomes "tired", "gave" never "game"), and leaves names after "vs" alone.
public enum TellSpelling {
    /// The whole correction: aliases, umlauts, stretched letters, typos, then number words.
    public static func correct(_ text: String) -> String {
        let fixed = fixWords(translate(text))
        return numberWords(fixed)
    }

    // MARK: Words

    /// Every word the parser's lists use, split from their phrases, plus the server's words (`TellLexicon`).
    /// Rebuilt once when the downloaded lexicon changes.
    static var vocabulary: Set<String> {
        let (lexicon, generation) = TellLexiconStore.shared.state
        cacheLock.lock(); defer { cacheLock.unlock() }
        if let cached = cache, cached.generation == generation { return cached.words }
        var all: [String] = TellParser.vocabularySources.flatMap { $0 }
        all += TellParser.weekdays.flatMap(\.names) + TellParser.months.flatMap(\.names)
        all += TellParser.regionWords.flatMap(\.0) + TellParser.areaWords.flatMap(\.0) + TellParser.goalWords.flatMap(\.0)
        all += (extra + " " + parserWords).split(whereSeparator: { $0 == " " || $0 == "\n" }).map(String.init)
        all += lexicon.allWords
        var words = Set<String>()
        for phrase in all {
            for word in TellParser.tokens(phrase.lowercased()) where word.count >= 3 && !word.contains(where: \.isNumber) { words.insert(word) }
        }
        cache = (generation, words)
        return words
    }
    nonisolated(unsafe) private static var cache: (generation: Int, words: Set<String>)?
    private static let cacheLock = NSLock()

    /// Real words never corrected: the built-in list plus the server's `keep`.
    static func isCommon(_ word: String) -> Bool {
        common.contains(word) || TellLexiconStore.shared.lexicon.keep.contains(word)
    }

    /// Words used inside the parser's functions rather than its lists.
    static let extra = """
    practice practices training trainings session workout workouts game games match matches tournament tournaments meet meets race races \
    tomorrow today tonight yesterday morning afternoon evening weekend week weeks month next last this until till through \
    cancelled canceled cancel postponed moved rescheduled called extra double scrimmage scrimmages coach team teammates \
    sick ill travel travelling traveling holiday holidays vacation exams exam school study studying finals midterms quiz test tests \
    season preseason offseason dryland start starts begins ends over \
    hurts hurt hurting pain painful injured injury sprained twisted pulled strained sore tired \
    want wanna goal goals improve better become faster stronger \
    minutes minute hours hour only just have time plenty \
    won lost draw tied beat scored played final finals placed came finished \
    gym weights lifted lifting legs leg upper lower body chest back shoulders arms core abs \
    push pull ups pushups situps squats deadlifts bench rows curls lunges planks \
    against versus heute morgen gestern übermorgen vorgestern training spiel turnier wettkampf krank reise urlaub ferien \
    prüfung prüfungen klausur klausuren schule müde kaputt platt schmerzen verletzt knie schulter rücken hüfte \
    einheit woche wochenende nächste nächsten abgesagt fällt verschoben gewonnen verloren unentschieden \
    one two three four five six seven eight nine ten eleven twelve fifteen twenty thirty forty fifty sixty hundred \
    eins zwei drei vier fünf sechs sieben acht neun zehn zwanzig dreißig hundert
    """


    /// Every word in TellParser.swift's own text (its inline lists), so the edit distance never "corrects" a word the parser
    /// reads. Regenerate when the parser gains words: python3 tools/tell-words.py (prints this list).
    static let parserWords = """
    abend aber abgesagt abi abiprüfung abitur able abs absolutely accelerate acceleration accelerations access ache aches \
    achilles achillessehne aching achy acl act adductor adductors adduktoren adult aerobicfitness after afternoon again \
    against agile agility airdyne all alles alright also amazing and anderthalb anfang angeschlagen ankle ankles \
    anstrengend antritt anxiety anxious any anymore apr april arch are arm arme arms arnold assault assist assists athle \
    athletiktraining auf aufregung aug august aus ausdauer ausfallschritte ausflug ausgefallen ausgelaugt auswärtsspiel \
    away awful back bad badly ball band bands bandscheibe banged bank bankdrücken bar barbell barbells barely bat bauch \
    bauchübungen bayern beat beaten become beerdigung before begin beginning beginnt begins bein beinarbeit beinbeuger \
    beine beinpresse beintraining bench beschleunigung beschäftigt besser best bet better beweglich beweglichkeit bicep \
    biceps big bike biked bin bio biology bis bisschen bit bitte bizeps body bodyweight booty bout box break bronchitis \
    bruise bruised brust brustbein brutal bug bugs bulgarian bulgarians bum bumped bunch burned burnt busy but bye bänder \
    bänderriss cable cables calf called calves came camp can cancel canceled cancelled cannot cant cardio career carries \
    carry caught central challenge championship championships change checked chem chemistry chest chill chills chin chinups \
    choke christmas ciao class classes cleans clears clicking climber closed coach cold collarbone combine competition \
    completely concentrate concentration concussed concussion conditioning conference confidence confident contest cooked \
    cool copenhagen core corona court covid cramp cramping cramps crazy crunches crushed cuff cup curl curls cutting cycled \
    cycling danke darm das daumen day days dbs dead deadlift deadlifts dec december decent defeated dehnen delts dem den \
    der derby des destroyed dez dezember did didn die dienstag diese dieses dips direction dislocated districts doctor \
    doesn doms don donnerstag dont door doppeleinheit double down dragging drained draw dribbling drills dritte dritten \
    druck dry dryland dual duals due dull dumbbell dumbbells dumbell dumbells dunk durch earlier early easy eigengewicht \
    ein eine eineinhalb einer einheit einheiten einschließlich elbow elbows ellbogen ellenbogen elliptical end ende endet \
    endgeschwindigkeit endless ends endurance english entspannt entzündet entzündung equipment erg ergo ergometer erholung \
    erkältet erkältung erledigt erschöpft erste ersten essay etwas evening event everything exam exams exhausted explosiv \
    explosive extensions extra extrem extremely face fahrrad fall familienfeier family farmer faschingsferien faster \
    fatigued feb februar february feel feeling feels feet ferien ferse fertig fever fieber field film final finale finals \
    findet fine finger fingers finished finishes first fit fitness fitnessband fitnessstudio fitter flat flexibility \
    flexible flexor flexors fliege flight flu flug flying flys focus focused fokus food foot footwork for forearm forearms \
    form forty fourth free frei freien freitag french fresh freundschaftsspiel fri friday fried friendly frisch from front \
    früh full functions funeral fuß fußsohle fällt fühle für füße game ganze ganzer gas gassed gegen gehirnerschütterung \
    geht gehts gelaufen gelenkig gemacht genug geprellt geradelt geräte geschlagen geschossen geschwollen geschwommen \
    gespielt gesprintet gestern gestoßen gesund gesäß get gets gewicht gewonnen gezerrt gibt glute glutes goal goals goblet \
    going gone gonna good got great grippaler grippe groggy groin gut guten gym hab habe haben had haha hahaha halbe \
    halbfinale half hallo hals halsschmerzen halswirbel hammies hamstring hamstrings hand handgelenk hands hang hantel \
    hantelbank hanteln happen happening hard hardly hart has hat hatte hatten hattrick hauptsächlich have hawks head health \
    healthy heats heavy heel heels heftig heimspiel heimtraining hell hello herbstferien heute hex hey high higher hiit \
    hill hinge hip hips history hit hiya hochzeit hold holiday holidays hollow home homework hope horse hotel hour hours \
    hrs humple hurt hurting hurts hände höchstgeschwindigkeit höher höllisch hüftbeuger hüfte hüften ice ich ill improve \
    incline including infection infekt injured injury insane intense intervals inverted invitational ist jamboree jammed \
    jan januar january jello jelly jog joggen jogging jul juli july jump jumping jumps jun june juni just jänner kabelzug \
    kann kaputt kaum kein keine kettlebell kettlebells keys killer killin killing kills kilos kind kinda klassenarbeit \
    klassenarbeiten klassenfahrt klausur klausuren klausurenphase klimmzugstange klimmzüge knackered knee kneecap knees \
    knie kniebeuge kniebeugen kniescheibe knock known knöchel kommende kommenden kommendes komplett kondition konzentration \
    konzentrieren kopf kopfverletzung kraft krafteinheit kraftraum krafttraining krampf krank kreuz kreuzband kreuzheben \
    kräftiger krämpfe kränklich kurz kurzhantel kurzhanteln körper labrum lahm land landmine langhantel laps last lat late \
    later lats latzug lauf laufband laufen lbs league leg legs leicht leiste lendenwirbel lernen lernphase less letzte \
    letzten liegestütze lift lifted lifting ligaspiel light like limping little loads locker lol long longer loop los \
    losgeht losing loss lost lot lots lower lowerstrength lowrunning lumbar lunge lunges länger läufe machen machine \
    machines magen mai make mal man mannschaft mannschaftstraining many mar marathon march marker match math matt max maxed \
    maximum maxspeed may mcl med medicine medizinball meet mehr meisterschaft meisterschaften meniscus meniskus mental \
    mentally mich mid middle midterm midterms mies migraine migräne mild mile miles military min mindset mini minor mins \
    minute minuten minutes mir mit mitte mittwoch mobility moderate moin mon monday mono montag more morgen morning \
    mornings mostly move moved much muskelfaserriss muskelkater muss mvp märz möchte müde nach nachmittag nacken name \
    nationals neck need nehmen nein nerves nervous nervös neujahr new next nice nicht night non nonstop noodles nope nordic \
    nordics normal nose not nov november now nur nächste nächsten nächstes oberarm oberkörper oberschenkel oblique obliques \
    oct october off offseason ohne ohp okay okt oktober one only ordentlich osterferien out over overhead own pain painful \
    pallof part passen passing patella patellar pause pausentag pec pecs peloton pfingstferien phone physics place placed \
    plan plank planks plantar plate plates platt platz play played playoff playoffs please plenty plyo plyometrics plyos \
    points poisoning pokal pokalspiel poorly popped postponed pounds power powerful prac practice pre prellung preseason \
    press pressure probetraining project proper prüfung prüfungen prüfungsphase prüfungswoche puking pull pulldown \
    pulldowns pulled pulls pullup pullups pump punktspiel push pushups put quad quads qualifier qualifiers quarterfinal \
    quarterfinals quicker quiz quizzes race rack radfahren rained raise raises ran rdl rdls real really recital recover \
    recovered recovery regatta regeneration regionals reise reisen relaxed remind remis rennen rennrad repeat reps \
    resistance rest rib ribs richtig richtiges right ring rippe rippen road rode rolled romanian room rope rotator rough \
    row rowed rower rowing rows rubbery rudergerät rudern ruhetag rumpf run running runny russian rücken saison \
    saisonbeginn saisonende saisonstart saisonvorbereitung samstag sat saturday schienbein schlafen schlapp schlecht \
    schlüsselbein schmerz schmerzen schmerzfrei schmerzhaft schmerzt schneetraining schneller schnellkraft school \
    schularbeit schularbeiten schule schullandheim schulter schulterdrücken schultern schuss schwer schwimmen schädel \
    science scored scrimmage scrimmaging season seated second sectionals sehr seilspringen selbstbewusst selbstvertrauen \
    semifinal semifinals semis sep sept september servus session sets shape sharp shattered shin shins shoes shooting short \
    shot should shoulder shoulders show showcase shuttles sick side siegten silvester since sit situps ski skierg skill \
    skills skip skipping skull sled sleep slight slightly sluggish smith smoked snow snowed solid some sommerferien \
    sonnabend sonntag sore spanish speed spent spiel spine spinning splints split sportskill sprain sprained spring \
    springen sprint sprinted sprinten sprinting sprints spritzig spritzigkeit sprunggelenk sprungkraft sprungtraining \
    sprünge squat squats stair stairmaster stamina standardized stark start startet starting starts state statt stechen \
    stechend steif steißbein step sternum sticht stiff stinging stomach stop strain strained strength strep stressige \
    strong stronger studio study studying stunde stunden stärker suicides summer sun sunday sup super sure swam swelling \
    swim swimming swings swollen sätze tactics tag tage tagen tailbone take taking taktik tank team technik technique tell \
    tempo tendinitis tendonitis terrible test tests testspiel thank thanks thanksgiving that the theraband there they thigh \
    third this threw throat throbbing through throwing thru thrust thrusts thu thumb thurs thursday thx tie tied tight til \
    till time tiny tired toast today toe toes tomorrow ton tonight tons too took top tor tore torn tot total totally touch \
    tough tournament tourney town track train trained trainer trainieren trainiert training trainingsfrei trainingslager \
    trap traps travel traveling travelling treadmill trial triathlon tricep triceps trick trip trizeps trockentraining \
    tryout tryouts tschüss tue tues tuesday tun turnier tut tweak tweaked twisted twists two uhr umgeknickt unable \
    unbearable und under unentschieden unterarm unterarme unterwegs until upper upperbody upperstrength ups urlaub vacation \
    verbessern verdreht vereinstraining verletzt verletzung verloren verreisen verreist verschoben verstaucht versus \
    vertical verticaljump very viel viele viertelfinale visiting vocabulary vomiting vor vorbei vorbereitung \
    vorbereitungsphase vorgestern wade waden walk walkthrough wall wanna want war waren was water way weather wed wedding \
    wednesday week weekend weeks weh weight weightroom weights weihnachten weihnachtsferien well wendig wendigkeit wenig \
    wenn went werde werden were wettbewerb wettkampf whereas which while whole wholebody widerstandsband widerstandsbänder \
    wieder will win winter winterferien wir wirbelsäule with without woche wochen wochenende wollen won work worked workout \
    worn worse worst wrecked wrist wrists wurde wurden während yard yeah year yep yes yesterday you your zeh zehen zeit \
    zerrung ziel ziele zone zonked zuhause zum zur zusatztraining zwei zweite zweiten zwickt äöüß übelkeit über übermorgen \
    übers
    """

    /// Real words that look like a typo of a known one ("tried" ~ "tired", "heat" ~ "head", "gave" ~ "game"):
    /// never corrected. Common English and German words; the parser's own words are safe anyway.
    static let common: Set<String> = Set("""
    the a an and or but if then than that this these those there their they them we us our you your yours he she him her his \
    it its i me my mine was were is are am be been being have has had having do does did doing done will would shall should can \
    could may might must not no yes yeah yep nope ok okay so too very really just only also still even ever never always often \
    about above after again against all almost alone along already although among another any anyone anything anyway around as \
    at away because before behind below beside best better between both by came come comes coming could day days each early \
    else enough every everyone everything few find fine first for from full gave get gets getting give given gives go goes going \
    gone good got great half hand hard here high how however into just keep kept kind knew know known last late later least left \
    less let lets life like line little long look looked looking lot lots made make makes making many maybe mean means meant \
    more most much name near need needs new next nice now off old once one open other others out over own part past people \
    place plan put quite rather read ready right said same saw say says see seem seen set several show side since some something \
    sometimes soon sort still such sure take taken takes taking tell than thank thanks that the then there these thing things \
    think though thought through time times to told took toward tried tries try trying turn turned under up upon use used using \
    very want wanted wants way well went what when where which while who whole why will with within without word words work \
    worked works world would write wrote year years yet young \
    heat hear heal heard heart deal dear dead bead lead read real seal meal meat melt feet feel feels felt fell face pace rate \
    rice nice mice race lace care more code cure bore wore wire hire fire tire tires tires tried trie tries cried dried fried \
    black lack pack sack track crack snack stack hack jack back bank band hand land sand stand brand \
    life lift left list gift loft soft sift \
    lets less logs legs lags leg log lag \
    gate gave game came same name tame lame fame dame \
    tips lips hits hips ships chips dips trips \
    sock silk suck stick slick \
    rest test best west nest vest pest \
    form farm firm from \
    week weak wake woke \
    meet meat mate \
    hole whole hold holds told sold cold bold fold gold \
    near neat knee kneel \
    play plays played player players playing \
    class classes homework teacher teachers friends friend family mom dad parents brother sister home house car bus \
    phone text email message music movie game party birthday dinner lunch breakfast food water sleep slept bed \
    happy sad angry mad nervous excited bored stressed calm fun funny cool hot warm cold \
    morning noon night evening week month year \
    der die das und oder aber wenn dann als dass ist sind war waren bin bist hat habe haben hatte hatten wird werden \
    ich du er sie es wir ihr mein meine dein deine sein seine unser euer ein eine einen einem einer kein keine nicht \
    auch noch schon nur sehr mehr viel wenig ganz gut schlecht neu alt groß klein lang kurz hier dort jetzt immer nie \
    mit ohne für gegen über unter vor nach bei von zu aus auf in an um bis durch seit \
    machen mache macht gemacht gehen gehe geht gegangen kommen komme kommt gekommen sagen sage sagt gesagt \
    wollen will wollte können kann konnte müssen muss musste sollen soll sollte dürfen darf mögen mag möchte \
    tag tage woche monat jahr heute morgen abend nacht mittag zeit mal \
    schule lehrer freunde freund familie mama papa eltern bruder schwester haus auto essen wasser schlafen geschlafen bett
    """.split(whereSeparator: { $0 == " " || $0 == "\n" }).map(String.init))

    /// Chat spelling and common misspellings too far from the word for the edit distance.
    static let aliases: [String: String] = [
        // Days and times
        "tmrw": "tomorrow", "tmr": "tomorrow", "tmrow": "tomorrow", "tmmrw": "tomorrow", "tmorrow": "tomorrow", "2moro": "tomorrow",
        "2morrow": "tomorrow", "2mrw": "tomorrow", "tomoz": "tomorrow", "tomo": "tomorrow", "tdy": "today", "2day": "today",
        "tday": "today", "yday": "yesterday", "ytd": "yesterday", "yest": "yesterday", "ystrdy": "yesterday", "yesterdy": "yesterday",
        "tn": "tonight", "tonite": "tonight", "2nite": "tonight", "2night": "tonight", "wk": "week", "wks": "weeks", "wknd": "weekend",
        "wkend": "weekend", "weeknd": "weekend", "mins": "minutes", "hrs": "hours", "hr": "hour",
        "weds": "wednesday", "wednes": "wednesday", "wensday": "wednesday", "wendsday": "wednesday", "wednsday": "wednesday",
        "thur": "thursday", "thrus": "thursday", "thurday": "thursday", "thrusday": "thursday", "frday": "friday", "firday": "friday",
        "saterday": "saturday", "satuday": "saturday", "satday": "saturday", "sunady": "sunday", "tues": "tuesday", "tuseday": "tuesday",
        "teusday": "tuesday", "monady": "monday",
        // Training words
        "prac": "practice", "practise": "practice", "practises": "practices", "pracc": "practice", "pratice": "practice",
        "pactice": "practice", "prctice": "practice", "trainin": "training", "trainig": "training", "traning": "training",
        "workin": "working", "wrkout": "workout", "wrkt": "workout", "excercise": "exercise", "excersize": "exercise",
        "exersise": "exercise", "excercises": "exercises", "tourney": "tournament", "tourny": "tournament", "turney": "tournament",
        "scrim": "scrimmage", "scrimm": "scrimmage", "scrimage": "scrimmage", "comp": "competition",
        "pushup": "push-up", "pushups": "push-ups", "pressups": "push-ups", "situp": "sit-up", "situps": "sit-ups", "pullup": "pull-up",
        "pullups": "pull-ups", "chinups": "chin-ups", "chinup": "chin-up", "sqauts": "squats", "sqats": "squats", "deadlfit": "deadlift",
        // Body and how it feels
        "soar": "sore", "sorre": "sore", "hammy": "hamstring", "hammys": "hamstrings", "hammies": "hamstrings", "quadz": "quads",
        "calfs": "calves", "kneee": "knee", "ancle": "ankle", "ankel": "ankle", "shoudler": "shoulder",
        "sholder": "shoulder", "sholders": "shoulders", "shouder": "shoulder", "hurst": "hurts", "hrts": "hurts", "hurtin": "hurting",
        "tierd": "tired", "tird": "tired", "tiered": "tired", "exausted": "exhausted", "exhuasted": "exhausted", "sik": "sick",
        "conccussion": "concussion", "concusion": "concussion", "concusssion": "concussion",
        // Chat words
        "cant": "can't", "dont": "don't", "didnt": "didn't", "doesnt": "doesn't", "isnt": "isn't", "wasnt": "wasn't",
        "arent": "aren't", "werent": "weren't", "wont": "won't", "havent": "haven't", "hasnt": "hasn't", "couldnt": "couldn't",
        "shouldnt": "shouldn't", "wouldnt": "wouldn't", "im": "i'm", "ive": "i've", "id": "i'd", "theres": "there's",
        "thats": "that's", "whats": "what's", "u": "you", "ur": "your", "r": "are", "pls": "please", "plz": "please", "bc": "because",
        "cuz": "because", "cos": "because", "w": "with", "wit": "with", "w/o": "without", "rn": "right now", "abt": "about",
        "gotta": "got to", "sorta": "sort of", "alot": "a lot", "lotta": "lot of", 
        "realy": "really", "rly": "really", "rlly": "really", "vry": "very", "abit": "a bit", "lil": "little", 
        // German chat and missing umlauts the edit distance can't reach
        "heut": "heute", "morgn": "morgen", "gestan": "gestern", "trainng": "training", "nich": "nicht",
        "hab": "habe", "grad": "gerade", "bissl": "bisschen", "bisl": "bisschen", "bissel": "bisschen", "nen": "einen", 
        "fussball": "fußball", "fuss": "fuß", "fuesse": "füße", "gross": "groß", "muskelkatter": "muskelkater",
    ]

    // MARK: Other languages

    /// Server languages (`TellLexicon.languages`): their words and phrases become the English the parser reads,
    /// longest phrase first ("me duele la rodilla" → "hurts knee"). English and German need none of this.
    static func translate(_ text: String) -> String {
        let text = translateUnspaced(text)
        let (table, longest) = translations
        guard !table.isEmpty, let regex = try? NSRegularExpression(pattern: #"[\p{L}\p{M}][\p{L}\p{M}'’-]*"#) else { return text }
        let ns = text as NSString
        let matches = regex.matches(in: text, range: NSRange(location: 0, length: ns.length))
        let words = matches.map { ns.substring(with: $0.range) }
        var out = ""
        var cursor = 0
        var index = 0
        while index < matches.count {
            var found: (length: Int, to: String)?
            if let candidates = table[words[index]] {
                for length in stride(from: min(longest, matches.count - index), through: 1, by: -1) {
                    // Only words with nothing but spaces between them make a phrase.
                    let joined = (index..<(index + length)).allSatisfy { k in
                        k == index || ns.substring(with: NSRange(location: matches[k - 1].range.upperBound,
                                                                 length: matches[k].range.location - matches[k - 1].range.upperBound))
                            .allSatisfy(\.isWhitespace)
                    }
                    guard joined else { continue }
                    let key = words[index..<(index + length)].joined(separator: " ")
                    if let to = candidates[key] { found = (length, to); break }
                }
            }
            if let found {
                let start = matches[index].range.location
                let end = matches[index + found.length - 1].range.upperBound
                out += ns.substring(with: NSRange(location: cursor, length: start - cursor)) + found.to
                cursor = end
                index += found.length
            } else {
                index += 1
            }
        }
        return out + ns.substring(from: cursor)
    }

    /// First word → (whole phrase → English), and the longest phrase in words. Rebuilt when the lexicon changes.
    static var translations: ([String: [String: String]], Int) {
        let (lexicon, generation) = TellLexiconStore.shared.state
        cacheLock.lock(); defer { cacheLock.unlock() }
        if let cached = translationCache, cached.generation == generation { return (cached.table, cached.longest) }
        var table: [String: [String: String]] = [:]
        var longest = 1
        for code in lexicon.languages.keys.sorted() {
            for (from, to) in lexicon.languages[code]?.phrases ?? [:] {
                let parts = from.split(separator: " ").map(String.init)
                guard let first = parts.first else { continue }
                table[first, default: [:]][parts.joined(separator: " ")] = to
                longest = max(longest, parts.count)
            }
        }
        translationCache = (generation, table, min(longest, 8))
        return (table, min(longest, 8))
    }
    nonisolated(unsafe) private static var translationCache: (generation: Int, table: [String: [String: String]], longest: Int)?

    /// Japanese (and any script written without spaces): a phrase is found inside the text, longest first, and becomes
    /// its English with spaces around it ("膝が痛い" → " knee hurts ").
    static func translateUnspaced(_ text: String) -> String {
        guard text.unicodeScalars.contains(where: isUnspaced) else { return text }
        var out = text
        for (from, to) in unspacedPhrases where out.contains(from) {
            out = out.replacingOccurrences(of: from, with: " \(to) ")
        }
        return out
    }

    static func isUnspaced(_ scalar: Unicode.Scalar) -> Bool {
        switch scalar.value {
        case 0x3040...0x30FF, 0x3400...0x4DBF, 0x4E00...0x9FFF, 0xFF66...0xFF9F: true   // kana, kanji, half-width kana
        default: false
        }
    }

    static var unspacedPhrases: [(String, String)] {
        let (lexicon, generation) = TellLexiconStore.shared.state
        cacheLock.lock(); defer { cacheLock.unlock() }
        if let cached = unspacedCache, cached.generation == generation { return cached.phrases }
        var phrases: [(String, String)] = []
        for code in lexicon.languages.keys.sorted() {
            for (from, to) in lexicon.languages[code]?.phrases ?? [:] where from.unicodeScalars.contains(where: isUnspaced) {
                phrases.append((from, to))
            }
        }
        phrases.sort { $0.0.count != $1.0.count ? $0.0.count > $1.0.count : $0.0 < $1.0 }
        unspacedCache = (generation, phrases)
        return phrases
    }
    nonisolated(unsafe) private static var unspacedCache: (generation: Int, phrases: [(String, String)])?

    // MARK: Correcting

    static func fixWords(_ text: String) -> String {
        guard let regex = try? NSRegularExpression(pattern: #"[a-zäöüß][a-zäöüß/]*"#) else { return text }
        let ns = text as NSString
        var out = ""
        var cursor = 0
        // Names after "vs", "against", "gegen" stay as written ("vs. Westfield").
        var protectNext = 0
        for match in regex.matches(in: text, range: NSRange(location: 0, length: ns.length)) {
            out += ns.substring(with: NSRange(location: cursor, length: match.range.location - cursor))
            let word = ns.substring(with: match.range)
            if protectNext > 0 {
                out += word
                protectNext -= 1
            } else {
                out += fix(word)
            }
            if ["vs", "against", "versus", "gegen", "vs."].contains(word) { protectNext = 3 }
            cursor = match.range.location + match.range.length
        }
        out += ns.substring(from: cursor)
        return out
    }

    /// One word, corrected when it is clearly a typo of a word the parser knows.
    static func fix(_ word: String) -> String {
        if let alias = aliases[word] ?? TellLexiconStore.shared.lexicon.aliases[word] { return alias }
        if word.contains("/") { return word }
        if vocabulary.contains(word) || isCommon(word) { return word }
        // "soooo", "tiiired": a run of three or more becomes two, then one.
        let two = collapse(word, keep: 2)
        if two != word, vocabulary.contains(two) || isCommon(two) { return two }
        let one = collapse(word, keep: 1)
        if one != word, vocabulary.contains(one) || isCommon(one) { return one }
        // German typed without umlauts: "muede" → "müde", "pruefung" → "prüfung", "fuss" → "fuß".
        for umlaut in umlautForms(two) where vocabulary.contains(umlaut) { return umlaut }
        let base = two
        guard base.count >= 4 else { return word }
        // A form of a known word ("drill" next to "drills", "lifted" next to "lift") is a real word: left alone.
        var forms = [base + "s", base + "es"]
        if base.hasSuffix("s") { forms.append(String(base.dropLast())) }
        if base.hasSuffix("es") { forms.append(String(base.dropLast(2))) }
        if base.hasSuffix("ed") { forms += [String(base.dropLast()), String(base.dropLast(2))] }
        if base.hasSuffix("ing") { forms += [String(base.dropLast(3)), String(base.dropLast(3)) + "e"] }
        for stem in forms where stem.count >= 3 && vocabulary.contains(stem) { return word }
        // The closest known word, when only one is that close.
        let chars = Array(base)
        var best: (word: String, distance: Int)?
        var tie = false
        for candidate in vocabulary {
            let length = max(candidate.count, chars.count)
            let limit = length >= 8 ? 2 : 1
            guard abs(candidate.count - chars.count) <= limit, candidate.first == chars.first || length >= 6 else { continue }
            let other = Array(candidate)
            let d = distance(chars, other, limit: limit)
            guard d <= limit else { continue }
            // Four letters: no swapped-out letter (gave/game, heat/head are real words); a missing,
            // extra or swapped letter is fine (knne, kene).
            if chars.count == 4 || other.count == 4, d == 1, chars.count == other.count, !isTransposition(chars, other) { continue }
            if let current = best {
                if d < current.distance { best = (candidate, d); tie = false } else if d == current.distance && candidate != current.word { tie = true }
            } else {
                best = (candidate, d)
            }
        }
        guard let best, !tie else { return word }
        return best.word
    }

    static func collapse(_ word: String, keep: Int) -> String {
        var out = ""
        var run = 0
        var previous: Character?
        for c in word {
            run = c == previous ? run + 1 : 1
            previous = c
            if run <= keep || (keep == 2 && run <= 2) { out.append(c) }
        }
        return keep == 1 ? String(out.reduce(into: [Character]()) { acc, c in if acc.last != c { acc.append(c) } }) : out
    }

    static func umlautForms(_ word: String) -> [String] {
        guard word.contains("ae") || word.contains("oe") || word.contains("ue") || word.contains("ss") else { return [] }
        let umlauts = word.replacingOccurrences(of: "ae", with: "ä").replacingOccurrences(of: "oe", with: "ö").replacingOccurrences(of: "ue", with: "ü")
        return [umlauts, umlauts.replacingOccurrences(of: "ss", with: "ß"), word.replacingOccurrences(of: "ss", with: "ß")]
    }

    static func isTransposition(_ a: [Character], _ b: [Character]) -> Bool {
        guard a.count == b.count else { return false }
        let diff = a.indices.filter { a[$0] != b[$0] }
        return diff.count == 2 && diff[1] == diff[0] + 1 && a[diff[0]] == b[diff[1]] && a[diff[1]] == b[diff[0]]
    }

    /// Optimal string alignment distance (Levenshtein plus swapped neighbours), stopping early past `limit`.
    static func distance(_ a: [Character], _ b: [Character], limit: Int) -> Int {
        if a == b { return 0 }
        let n = a.count, m = b.count
        if n == 0 || m == 0 { return max(n, m) }
        var before = [Int](repeating: 0, count: m + 1)
        var previous = Array(0...m)
        var current = [Int](repeating: 0, count: m + 1)
        for i in 1...n {
            current[0] = i
            var rowMin = current[0]
            for j in 1...m {
                let cost = a[i - 1] == b[j - 1] ? 0 : 1
                var value = min(previous[j] + 1, current[j - 1] + 1, previous[j - 1] + cost)
                if i > 1, j > 1, a[i - 1] == b[j - 2], a[i - 2] == b[j - 1] { value = min(value, before[j - 2] + 1) }
                current[j] = value
                rowMin = min(rowMin, value)
            }
            if rowMin > limit { return limit + 1 }
            before = previous
            previous = current
        }
        return previous[m]
    }

    // MARK: Number words

    static let numbers: [String: Int] = [
        "one": 1, "two": 2, "three": 3, "four": 4, "five": 5, "six": 6, "seven": 7, "eight": 8, "nine": 9, "ten": 10, "eleven": 11,
        "twelve": 12, "fifteen": 15, "twenty": 20, "thirty": 30, "forty": 40, "fifty": 50, "sixty": 60, "ninety": 90, "hundred": 100,
        "a couple of": 2, "a couple": 2, "a few": 3, "a hundred": 100, "a dozen": 12,
        "ein": 1, "eine": 1, "einen": 1, "zwei": 2, "drei": 3, "vier": 4, "fünf": 5, "sechs": 6, "sieben": 7, "acht": 8, "neun": 9,
        "zehn": 10, "zwölf": 12, "fünfzehn": 15, "zwanzig": 20, "dreißig": 30, "vierzig": 40, "fünfzig": 50, "sechzig": 60,
        "neunzig": 90, "hundert": 100, "ein paar": 3,
    ]

    /// "two days" → "2 days", "zwanzig Minuten" → "20 minuten", "fifty push-ups" → "50 push-ups". Only before a unit,
    /// so "one more" or "eine Woche" stay words ("for a week" is read as such).
    static func numberWords(_ text: String) -> String {
        let units = #"(days?|tagen?|tage|hours?|stunden?|minutes?|mins?|minuten|weeks|wochen|push-?ups?|liegestütze[n]?|reps|sets|times|mal|sprints|laps|km|miles?)"#
        var out = text
        for (word, value) in numbers.sorted(by: { $0.key.count > $1.key.count }) {
            let pattern = "\\b" + NSRegularExpression.escapedPattern(for: word) + "\\s+" + units + "\\b"
            guard let regex = try? NSRegularExpression(pattern: pattern) else { continue }
            let ns = out as NSString
            var result = ""
            var cursor = 0
            for match in regex.matches(in: out, range: NSRange(location: 0, length: ns.length)) {
                result += ns.substring(with: NSRange(location: cursor, length: match.range.location - cursor))
                let unit = ns.substring(with: match.range(at: 1))
                // "ein/eine/einen Tag" stays (a single day reads fine as it is).
                if value == 1 && ["ein", "eine", "einen"].contains(word) { result += ns.substring(with: match.range) } else { result += "\(value) \(unit)" }
                cursor = match.range.location + match.range.length
            }
            result += ns.substring(from: cursor)
            out = result
        }
        return out
    }
}
