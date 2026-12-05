class_name Chapter2Dialogue
extends RefCounted

## Every Chapter 2 line in one table: speaker, English text, optional face
## texture. The director reads it so the prose stays in one auditable place.

const LINES := {
	"rizki_taunt": ["Rizki", "No way. Top score in the entire class, on that clunky hand-me-down?", "face_teen_smug.png"],
	"dimas_taunt": ["Dimas", "Seriously - look at how thick that thing is. How did someone whose family can barely afford a decent computer beat all of us?", "face_teen_smug.png"],
	"indah_closes": ["Narrator", "Indah quietly closes the laptop lid and looks down at her desk.", ""],
	"corridor_walk": ["Indah", "I just need to walk this off. The corridor, the yard, anywhere but here.", "face_indah_worried.png"],
	"whisper_1": ["Classmate", "Must have borrowed the answers.", ""],
	"whisper_2": ["Classmate", "Looks like a fossil on her desk.", ""],
	"whisper_3": ["Classmate", "Careful, do not catch the lag!", ""],
	"whisper_4": ["Classmate", "My phone charges faster than that thing boots.", ""],
	"whisper_5": ["Classmate", "Top score? Sure. On that?", ""],
	"ayu_support": ["Ayu", "Do not listen to them, Indah. You earned every point fairly.", "face_happy.png"],
	"chat_caption": ["Narrator", "Dimas posts a photo of the laptop in the Class X-4 Study Group.", ""],
	"chat_post_1": ["Dimas", "Guess our class champ runs on a brick from 2012 lol.", ""],
	"chat_post_2": ["Rizki", "bro the fan sounds like a motorbike from here", ""],
	"chat_post_3": ["Classmate", "how did she even finish the exam on that?", ""],
	"chat_post_4": ["Classmate", "careful, it might explode before the next test", ""],
	"chat_post_5": ["Sinta", "i am not defending her but the score is real, i saw the answer sheet", ""],
	"chat_pressure_note": ["Narrator", "Just like we learned in Physics - a single push inside a connected system does not stay in one spot. Through peer-to-peer chatter, one mocking post spreads pressure everywhere at once.", ""],
	"indah_needs_air": ["Indah", "Even words on a screen affect both mind and body. I need some quiet air away from here.", "face_indah_sad.png"],
	"church_rest": ["Narrator", "The church is empty and cool. Indah sits on the last pew and lets her breathing slow down.", ""],
	"indah_prayer": ["Indah", "I am not going to answer them with anger. Please, just a little quiet.", "face_indah_determined.png"],
	"pak_hendra_message": ["Pak Hendra", "Reminder to Class X-4: tonight's Science Project worksheet on Pascal's Law is due by evening. Design and verify how pressure transmits in connected cylinders.", "face_adult_kind.png"],
	"indah_dusk_hurry": ["Indah", "Oh no - I need to get home before dark and finish my fluid project!", "face_indah_worried.png"],
	"indah_map_open": ["Indah", "The digital map is still open from class. If I treat the village like a triangle, the shortest way home is one straight line I can calculate.", "face_indah_determined.png"],
	"indah_notebook": ["Indah", "One push here, and the pressure arrives everywhere at once. Four times the area, four times the force - the same pressure, spread out.", "face_indah_happy.png"],
	"indah_sleep": ["Narrator", "Indah copies the calculation into her worksheet, packs her bag, and turns in for the night.", ""],
	"lab_check": ["Indah", "The sketch is right, but Bu Ratna always says to check the real apparatus before handing in a worksheet.", "face_indah_neutral.png"],
	"pak_hendra_lab": ["Pak Hendra", "Good, you are here early. Push the narrow plunger and read the gauge - the wide one should tell you what the pressure did.", "face_adult_kind.png"],
	"harsh_message": ["Unknown", "Why do you even go to school here? Just drop out already - you're way too poor to belong here.", ""],
	"indah_freeze": ["Narrator", "Indah freezes. Her hands tremble around the tablet.", ""],
	"indah_determined": ["Indah", "Fighting back with anger will not fix this. Bu Sari told us to document bullying calmly and report it.", "face_indah_determined.png"],
	"evidence_saved": ["Narrator", "Screenshot saved. The timestamp and the sender stay attached to the image.", ""],
	"bu_sari_report": ["Indah", "Bu, I saved the messages. I did not reply to them, and I did not delete anything.", "face_indah_neutral.png"],
	"bu_sari_answer": ["Bu Sari", "You handled this with remarkable courage, Indah. Not retaliating, and keeping clear evidence, helps us address this properly. You deserve a safe space to learn. Tomorrow Bu Ratna and I will hold a mediation session.", "face_adult_kind.png"],
	"mediation_orientation": ["Bu Sari", "Let us start with the context, because a complaint is only fair when everyone hears the whole situation. Class X-4 moved to laptop-based exams, and Indah's parents worked extra shifts for a second-hand machine.", "face_adult_kind.png"],
	"mediation_complication": ["Bu Ratna", "Then a photo of that laptop was posted in the class group with a mocking caption. Jealousy turned into online mockery, and the whole class felt the pressure.", "face_adult_kind.png"],
	"dimas_denial": ["Dimas", "It was just a joke. Everyone laughed.", "face_teen_smug.png"],
	"bu_sari_gentle": ["Bu Sari", "A joke is only a joke when everyone can laugh. Indah sat alone in this room with her screen and her heart rate.", "face_adult_kind.png"],
	"indah_effect": ["Indah", "I did not sleep well for days. My chest hurt before class, and I started checking the group chat before my homework. I do not want an apology that is only words - I want it to stop.", "face_indah_sad.png"],
	"dimas_sorry": ["Dimas", "I am sorry, Indah. I did not think about how it felt on your side.", "face_teen_sorry.png"],
	"rizki_sorry": ["Rizki", "Me too. I only added replies because everyone else was doing it.", "face_teen_sorry.png"],
	"bu_sari_close": ["Bu Sari", "That is what accountability sounds like. In English class we call this structure Orientation, Complication, Resolution - and you just walked through all three out loud.", "face_adult_kind.png"],
	"indah_resolution": ["Indah", "Words can spread pressure through a whole class. That means one honest sentence can travel just as far.", "face_indah_determined.png"],
	"chapter2_finale": ["Narrator", "The week ends quietly. The group chat is moderated, the saved evidence is filed, and Indah walks home with her chin up.", ""],
	"body_reacts": ["Narrator", "Indah's heart is still racing and her hands will not stay still. Her body is answering the screen before she has decided how to feel.", ""],
	"evidence_prompt": ["", "[E] Capture Screenshot Evidence", ""],
	"mediation_open": ["Bu Ratna", "Come in, Indah. Sit with us - we are here to listen, not to judge.", "face_adult_kind.png"],
	"dimas_walk_in": ["Narrator", "Dimas and Rizki walk in and take the two chairs opposite Indah.", ""],
	"route_triangle": ["Indah", "Church, school gate, home. One triangle, three measured sides, and I can solve the one that is missing.", "face_indah_determined.png"],
	"moral": ["Narrator", "Every word sent into a closed group carries pressure. Use that pressure to build people up, and report cruelty early instead of letting it spread.", ""],
}

static func line(key: String) -> Array:
	if LINES.has(key):
		return LINES[key]
	return ["Narrator", "", ""]
