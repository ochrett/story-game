class_name Chapter1Dialogue
extends RefCounted

## Every Chapter 1 line in one table: speaker, English text, optional face
## texture. Directors read it so the prose stays in one auditable place.

const LINES := {
	"opening_1": ["Narrator", "In a small village at the edge of the city lives a sixteen-year-old student named Indah Pradipta.", ""],
	"opening_2": ["Narrator", "Her parents work tirelessly every day just to meet basic household needs. Even so, Indah studies hard and dreams of proving herself at SMAN 1 Suka Maju.", ""],
	"bicycle": ["Indah", "Dad repaired the chain last week - today I am walking with time to spare.", "face_indah_neutral.png"],
	"neighbour_a": ["Neighbour", "Off to school early again, Indah? Have a great day!", "face_adult_kind.png"],
	"neighbour_b": ["Neighbour", "Keep up the hard work, Indah.", "face_adult_kind.png"],
	"pak_umar": ["Pak Umar", "Good morning, Indah! Almost assembly time - Class X-4 is waiting inside Wing A.", "face_adult_kind.png"],
	"school_arrive": ["Narrator", "At SMAN 1 Suka Maju, students gather beneath the terracotta roofs - some already carrying sleek laptops in padded sleeves.", ""],
	"bu_ratna_announce": ["Bu Ratna", "Good morning, Class X-4. Starting next week, our semester examination will move to a digital testing system. Every student must bring a working laptop.", "face_adult_kind.png"],
	"indah_worried": ["Indah", "A laptop... for next week's test? Where would my parents ever find money for that?", "face_indah_worried.png"],
	"dimas_taunt": ["Dimas", "Wait, you do not have a laptop yet? Better ask your parents quick.", "face_teen_smug.png"],
	"ayu_kind": ["Ayu", "Hey Indah, let me know if you need notes!", "face_happy.png"],
	"bu_ratna_reminder": ["Bu Ratna", "Remember, prepare your devices early so there are no surprises.", "face_adult_kind.png"],
	"indah_asks_home": ["Indah", "Ibu, Bapak... the school is moving the exam to a laptop. Every student must bring one.", "face_indah_worried.png"],
	"pak_darto_promise": ["Pak Darto", "Education matters most, Indah. Your mother and I will work extra shifts and figure something out before your exam.", "face_adult_kind.png"],
	"ibu_sri_promise": ["Ibu Sri", "You just keep studying with all your heart.", "face_adult_kind.png"],
	"box_arrives": ["Pak Darto", "We found something for you. It is not new, but it works.", "face_adult_kind.png"],
	"box_question": ["Indah", "What is inside?", "face_indah_neutral.png"],
	"gift_reveal": ["Indah", "A laptop! Even if it is second-hand, it is mine... Thank you so much, Ibu, Bapak!", "face_indah_happy.png"],
	"laptop_open": ["Indah", "It boots. The fan is loud and everything takes a while... but it boots.", "face_indah_determined.png"],
	"laptop_slow": ["Indah", "Two documents open and the screen freezes for a moment. The battery also drops while it idles.", "face_indah_worried.png"],
	"after_study": ["Indah", "My HDD cannot read and my battery drains fast - but the SSD still runs, and with power-saving mode tuned, I can still take the test!", "face_indah_happy.png"],
	"exam_compare": ["Indah", "Almost everyone has a faster laptop... Stay calm, Indah. You came to take the exam, not compare belongings.", "face_indah_neutral.png"],
	"bu_ratna_begin": ["Bu Ratna", "You may begin!", "face_adult_kind.png"],
	"exam_survived": ["Indah", "The bell. The test is finished, and the little laptop stayed awake to the end.", "face_indah_determined.png"],
	"results_reveal": ["Bu Ratna", "I have graded yesterday's digital exam. Everyone worked hard - and the highest score in Class X-4 belongs to... Indah Pradipta!", "face_adult_kind.png"],
	"results_indah": ["Indah", "Ibu, Bapak... I did it. All that work, and I did it.", "face_indah_happy.png"],
	"moral": ["", "Expensive facilities do not define the limits of anyone's achievement. With inclusive digital access and genuine determination, everyone deserves an equal chance to succeed.", ""],
}

static func line(key: String) -> Array:
	if LINES.has(key):
		return LINES[key]
	return ["Narrator", "", ""]

