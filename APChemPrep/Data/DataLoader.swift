import SwiftData
import Foundation

// These Codable structs mirror the JSON file format.
// They are only used temporarily during the seeding process —
// they get converted into SwiftData @Model objects and then discarded.

struct TopicJSON: Codable {
    let unitNumber: Int
    let title: String
    let description: String
    let colorHex: String
    let sections: [TopicSectionJSON]
    let flashcards: [FlashcardJSON]
    let questions: [PracticeQuestionJSON]
}

struct TopicSectionJSON: Codable {
    let title: String
    let body: String
    let keyTerms: [String]
}

struct FlashcardJSON: Codable {
    let front: String
    let back: String
}

struct PracticeQuestionJSON: Codable {
    let questionText: String
    let choices: [String]
    let correctIndex: Int
    let explanation: String
    let difficulty: String
}

// DataLoader reads all the JSON content files and inserts them into SwiftData.
// It is called once on first launch by SeedManager.
struct DataLoader {

    // All the JSON file names to load (one per AP Chem unit)
    private static let contentFiles = [
        "unit1_atomic_structure",
        "unit2_molecular_ionic",
        "unit3_intermolecular_forces",
        "unit4_chemical_reactions",
        "unit5_kinetics",
        "unit6_thermodynamics",
        "unit7_equilibrium",
        "unit8_acids_bases",
        "unit9_applications_thermo"
    ]

    // Load all nine units into SwiftData, plus create the initial UserProgress record.
    static func seedDatabase(context: ModelContext) {
        for fileName in contentFiles {
            guard let topicJSON = loadJSON(named: fileName) else {
                print("Warning: Could not load \(fileName).json")
                continue
            }
            insertTopic(topicJSON, into: context)
        }

        // Create the single UserProgress record
        let progress = UserProgress()
        context.insert(progress)

        try? context.save()
    }

    // Read and decode one JSON file from the app bundle
    private static func loadJSON(named fileName: String) -> TopicJSON? {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "json") else {
            print("Could not find \(fileName).json in bundle")
            return nil
        }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(TopicJSON.self, from: data)
        } catch {
            print("Failed to decode \(fileName).json: \(error)")
            return nil
        }
    }

    // Convert a TopicJSON into SwiftData objects and insert them
    private static func insertTopic(_ json: TopicJSON, into context: ModelContext) {
        let topic = Topic(
            unitNumber: json.unitNumber,
            title: json.title,
            unitDescription: json.description,
            colorHex: json.colorHex,
            sections: json.sections.map {
                TopicSection(title: $0.title, body: $0.body, keyTerms: $0.keyTerms)
            }
        )
        context.insert(topic)

        for cardJSON in json.flashcards {
            let card = Flashcard(front: cardJSON.front, back: cardJSON.back, topicID: topic.id)
            context.insert(card)
            topic.flashcards.append(card)
        }

        for qJSON in json.questions {
            let question = PracticeQuestion(
                topicID: topic.id,
                questionText: qJSON.questionText,
                choices: qJSON.choices,
                correctIndex: qJSON.correctIndex,
                explanation: qJSON.explanation,
                difficulty: qJSON.difficulty
            )
            context.insert(question)
            topic.questions.append(question)
        }
    }
}
