unit uGuideData;

{ RUANG 10 companion - guidebook content for Chapters 1 to 3.
  Text uses "|" as a line break (converted to LineEnding when loaded).
  No quiz answers are stored here on purpose. }

{$mode objfpc}{$H+}

interface

type
  TSubChapter = record
    Beat: string;      // '1.3'
    Short: string;     // short title for the list box
    Heading: string;   // full heading
    Happens: string;   // What Happens
    ToDo: string;      // What You Need to Do (steps, quest lines, navigation tip)
    Tip: string;       // Mini-game / calculator tip
  end;

function ChapterCount: Integer;
function ChapterTitle(Ch: Integer): string;
function ChapterOverview(Ch: Integer): string;
function SubCount(Ch: Integer): Integer;
function GetSub(Ch, Index: Integer): TSubChapter;

implementation

uses
  SysUtils;

var
  GTitles: array[1..3] of string;
  GOverview: array[1..3] of string;
  GSubs: array[1..3] of array of TSubChapter;

function NL(const S: string): string;
begin
  Result := StringReplace(S, '|', LineEnding, [rfReplaceAll]);
end;

procedure AddSub(Ch: Integer; const ABeat, AShort, AHeading, AHappens, AToDo, ATip: string);
var
  N: Integer;
begin
  N := Length(GSubs[Ch]);
  SetLength(GSubs[Ch], N + 1);
  GSubs[Ch][N].Beat := ABeat;
  GSubs[Ch][N].Short := AShort;
  GSubs[Ch][N].Heading := AHeading;
  GSubs[Ch][N].Happens := NL(AHappens);
  GSubs[Ch][N].ToDo := NL(AToDo);
  GSubs[Ch][N].Tip := NL(ATip);
end;

function ChapterCount: Integer;
begin
  Result := 3;
end;

function ChapterTitle(Ch: Integer): string;
begin
  Result := '';
  if (Ch >= 1) and (Ch <= 3) then
    Result := GTitles[Ch];
end;

function ChapterOverview(Ch: Integer): string;
begin
  Result := '';
  if (Ch >= 1) and (Ch <= 3) then
    Result := GOverview[Ch];
end;

function SubCount(Ch: Integer): Integer;
begin
  Result := 0;
  if (Ch >= 1) and (Ch <= 3) then
    Result := Length(GSubs[Ch]);
end;

function GetSub(Ch, Index: Integer): TSubChapter;
begin
  Result := GSubs[Ch][Index];
end;

{ ------------------------------------------------------------------ }
{ Chapter 1                                                           }
{ ------------------------------------------------------------------ }

procedure LoadChapter1;
begin
  GTitles[1] := 'Chapter 1 — The Technological Divide';
  GOverview[1] := NL(
    'Story: Indah Pradipta, sixteen, lives with her parents in Desa Suka Maju and walks Jalan Melati east to ' +
    'SMAN 1 Suka Maju every morning. Bu Ratna announces that the semester examination moves to a digital ' +
    'testing system and every student must bring a working laptop. Her parents cannot afford one, so they ' +
    'work extra shifts and surprise her with a second-hand machine. The laptop is a diagnostic puzzle: the ' +
    '500 GB hard disk is dead, the battery holds only 48 % of its design capacity, and the only usable ' +
    'storage is a 64 GB SSD with 41 GB free. Indah learns the hardware, picks a power mode that survives a ' +
    '90-minute exam, sits the exam while the school Wi-Fi drops twice, and ends the chapter with the ' +
    'highest score in Class X-4.|' +
    'Main locations: Indah’s house, Jalan Melati, the school yard at SMAN 1 Suka Maju, Wing A and Classroom X-4.|' +
    'Key characters: Indah Pradipta, Pak Darto, Ibu Sri, Bu Ratna, Dimas, Ayu, Pak Umar, two neighbours.|' +
    'STEM topics: Geography (rural–urban interaction), Informatics (SSD versus HDD), Physics (magnetic storage, ' +
    'Faraday’s law), Chemistry (the lithium-ion cell as a galvanic cell), Mathematics (a runtime model and its ' +
    'derivative), percentage reasoning.|' +
    'Route (world metres): home door (-79, -8.45) → east along Jalan Melati → school gate (30, 4) → Wing A → ' +
    'Classroom X-4 (11.5, -17.95) → back home → back to school twice more.|' +
    'Calculator help: 1.6 uses the Battery tools and Storage Check; 1.7 uses Battery, Percentage Loss and Storage Check.|' +
    'Controls: W A S D move, Shift sprint, Space jump, E interact / continue dialogue, left mouse button ' +
    'advances dialogue and presses buttons, Esc pause.');
  SetLength(GSubs[1], 0);

  AddSub(1, '1.1', 'Opening: the village and the walk',
    'Opening: the village and the walk to school',
    'The chapter card CHAPTER 1 / The Technological Divide fades in over a wide shot of Desa Suka Maju. Two ' +
    'narration lines introduce Indah, her parents’ daily work, and her ambition at SMAN 1 Suka Maju. The ' +
    'camera settles on her at the front door of the blue-roofed house at the west end of the village. ' +
    'Control returns to the player.',
    '1. Watch the opening. Nothing is interactive until the camera releases.|' +
    '2. Read the new objective. This beat hands over the walk that 1.2 completes.||' +
    'Quest: Follow Jalan Melati east to SMAN 1 Suka Maju.|' +
    'Step: Walk to the school gate|' +
    'Waypoint: SMAN 1 Suka Maju at (30, 4)||' +
    'Navigation tip: Leave the porch, turn right onto Jalan Melati and keep the rice terraces on your left. ' +
    'The gate is the terracotta-roofed opening at the east end of the lane. The green quest ring only appears ' +
    'outdoors, so it is visible from the moment control returns.',
    'Mini-game: none. This beat is pure cutscene plus the first objective.|Calculator: none.');

  AddSub(1, '1.2', 'Jalan Melati: the walk to the gate',
    'Jalan Melati: the walk to the gate',
    'Ambient villagers are placed along the lane and greet Indah as she passes: her bicycle by the house, ' +
    'two neighbours, and Pak Umar near the gate (“Good morning, Indah! Almost assembly time - Class X-4 is ' +
    'waiting inside Wing A.”). The walk is the chapter’s only free exploration of the village before the ' +
    'school scenes.',
    '1. Walk east along Jalan Melati until the objective clears at the gate; the trigger radius is 7 m.|' +
    '2. Optional: talk to any ambient NPC with E (each has one line and no quest value).|' +
    '3. Stand in the gate ring to end the beat.||' +
    'Quest: Follow Jalan Melati east to SMAN 1 Suka Maju. (carried over from 1.1)|' +
    'Step: Walk to the school gate|' +
    'Waypoint: SMAN 1 Suka Maju at (30, 4)||' +
    'Navigation tip: The lane is straight; do not follow the paddy bunds north, they dead-end at the ' +
    'terraces. The minimap’s green dot tracks the gate the whole way.',
    'Mini-game: none.|Calculator: none.');

  AddSub(1, '1.3', 'Classroom X-4: wall map and seat',
    'Classroom X-4: the wall map, the seat and the announcement',
    'A bell rings over the school exterior. Inside X-4, Dimas smirks (“Wait, you do not have a laptop yet? ' +
    'Better ask your parents quick.”) and Ayu offers notes. The lesson turns to the wall map: three pins on ' +
    'a sketched region, Desa Suka Maju on the west, Kota on the east, and Jalan Melati as the single ' +
    'corridor between them. After the map check Indah takes her seat in the back row by the window, and ' +
    'Bu Ratna announces the digital semester exam. The bell releases the class.',
    '1. Walk to the classroom door and press E at the prompt “Enter Classroom X-4”.|' +
    '2. Walk to the wall map at the front-left of the room and press E at “Study the wall map”.|' +
    '3. In the map window, click all three ? pins (Village Edge, Jalan Melati Corridor, City Hub), then answer ' +
    'the check question. The Add Spatial Note button unlocks only after all three pins are read.|' +
    '4. Close the window and walk to the back-row desk (R4-C6, window side) to trigger the announcement.|' +
    '5. After the scene, leave through the classroom door (“Go outside”), then walk west along Jalan Melati ' +
    'to your house.||' +
    'Quest (door): Enter Wing A and reach Classroom X-4. / Use the classroom door / Classroom X-4 at (11.5, -17.95)|' +
    'Quest (map): Study the wall map at the front of the classroom. / Geography: Desa and Kota / Wall map|' +
    'Quest (seat): Take your seat in the back row, window side. / Sit at desk R4-C6 / Your seat|' +
    'Quest (home): Leave class and head home to tell Ibu Sri and Pak Darto. / Leave through the classroom ' +
    'door → Go home through the village / Indah house at (-79, -8.45)||' +
    'Navigation tip: The wall map hangs above the front-left cupboard; a gold floor ring marks the ' +
    'interaction point under it. Desk R4-C6 is the back row nearest the window; the seat marker is on the floor ' +
    'between the desk and the wall. The classroom’s only exit is the door on the west wall.',
    'Mini-game: “Geography - Rural and Urban Space”. Three reading pins, then one check question with three ' +
    'options. A wrong click only prints feedback and the options stay live, so the window cannot be failed. ' +
    'Think about what the village and the city each supply.|Calculator: none (reading task).');

  AddSub(1, '1.4', 'Home: telling Ibu Sri and Pak Darto',
    'Home: telling Ibu Sri and Pak Darto',
    'Indah comes through the front door and tells her parents that every student must bring a laptop. Pak ' +
    'Darto answers that education matters most and that he and Ibu Sri will work extra shifts; Ibu Sri tells ' +
    'her to keep studying. The scene ends with a wrapped box waiting on the low table beside the sofa.',
    '1. Walk home along Jalan Melati and enter the house at the front door (“Enter home”).|' +
    '2. Inside, walk to the box on the table and press E at “Look at the box”.||' +
    'Quest: Rest for the evening. Your parents have a surprise.|' +
    'Step: Look at the box on the table|' +
    'Waypoint: Box at (1.6, 2.35)||' +
    'Navigation tip: The box sits on the low table between the sofa and the kitchen counter, on the ' +
    'right-hand side of the room as you come in. The study desk is the opposite corner (east wall); do not ' +
    'confuse the two.',
    'Mini-game: none.|Calculator: none.');

  AddSub(1, '1.5', 'The gift: a second-hand laptop',
    'The gift: a second-hand laptop',
    'Pak Darto says they found something, “not new, but it works”. Indah opens the box: a worn laptop, ' +
    'which she accepts with delight. The laptop is placed on her study desk, and the objective becomes ' +
    'checking its condition. The fan noise and the slow boot are the first hints that this machine is a ' +
    'diagnostic problem, not a prop.',
    '1. Read the gift scene.|' +
    '2. Walk to the study desk in the east corner and press E at “Open the used laptop” (the prompt ' +
    'appears in 1.6).||' +
    'Quest: Take the used laptop to your study desk and check its condition.|' +
    'Step: Open the laptop|' +
    'Waypoint: Laptop at (3.9, -2.4)||' +
    'Navigation tip: The study desk is the corner with the monitor, the notebook and the pencil case. The ' +
    'bed is beside it; the door is behind you.',
    'Mini-game: none (the laptop window opens in 1.6).|Calculator: none.');

  AddSub(1, '1.6', 'Diagnostics: storage, drive, battery',
    'Diagnostics: storage, the hard drive and the battery',
    'The laptop boots slowly. Three teaching windows follow in sequence, all from the same desk:|' +
    '1. “Diagnosing the Used Laptop” - a two-tab report. The Storage tab lists an SSD (64 GB, Healthy - ' +
    'active boot drive) and an HDD (500 GB, Read error - not detected), with “Storage: 41 GB free on the SSD. ' +
    'The 500 GB mechanical drive does not answer the controller.” Run drive test confirms the platters click ' +
    'and stall. The Battery and Maths tab plots runtime against performance, prints the model dR/dp < 0, and ' +
    'offers four modes: Turbo 100%, Balanced 75%, Eco 55%, Power Saver 30%. Apply mode only unlocks the ' +
    'Close diagnosis button when the chosen mode clears both the 90-minute runtime and the 55 % performance floor.|' +
    '2. “Inside the Hard Drive” - a four-caption animated cutaway on magnetic storage and electromagnetic ' +
    'induction (A stack of spinning platters; Writing a bit with an electromagnet; Reading with Faraday’s law; ' +
    'Why this drive clicks vs SSD), seven seconds per caption, Watch again available.|' +
    '3. “The Battery: A Galvanic Cell” - an animated diagram of the lithium-ion cell: anode (-), cathode (+), ' +
    'electrolyte, separator, Li+ ions crossing the cell, and electrons flowing through the external laptop ' +
    'circuit, with redox half-reactions and an “I understand the cell” button.',
    '1. At the desk, press E at “Open the used laptop”.|' +
    '2. In the laptop window: open the Storage tab, press Run drive test, read the report; open Battery and ' +
    'Maths, select a mode, press Apply mode, then Close diagnosis.|' +
    '3. Read the hard-drive cutaway and close it (“Back to the study desk”).|' +
    '4. Read the galvanic-cell window and close it.|' +
    '5. Walk to the bed and press E at “Sleep”.||' +
    'Quest (diagnostics): Take the used laptop to your study desk and check its condition. / Open the laptop / Laptop|' +
    'Quest (sleep): Sleep well. The digital exam is tomorrow morning. / Go to bed / Bedroom at (2.75, -2.25)||' +
    'Navigation tip: All three windows open in place at the desk; you never leave the room. The bed is ' +
    'immediately west of the desk; the Sleep prompt triggers from the pillow side.',
    'Mini-game: two graded windows and one reading window. Apply mode rejects a mode that is too short (“Too ' +
    'risky...”) or too slow (the exam application needs at least 55% performance), so you can iterate freely. ' +
    'The hard-drive and galvanic-cell windows have no input and no score.|' +
    'Calculator: use “Battery Runtime & Discharge-Rate Optimizer” (C1) and “Battery: Compare Modes” for the ' +
    'runtime and its derivative, and “Storage Capacity Check” (C3) for the free space. The tools never mark ' +
    'the winning mode; compare the rows yourself.');

  AddSub(1, '1.7', 'Exam day: pack, walk, digital exam',
    'Exam day: pack, walk, sit the digital exam',
    'Title card “Exam Day”. Indah packs at home, walks the lane with her bag, and takes her seat while ' +
    'classmates compare machines (“Almost everyone has a faster laptop... Stay calm, Indah.”). Bu Ratna starts ' +
    'the test. The exam window is a three-question informatics paper with a live count-up clock; the school ' +
    'Wi-Fi drops after the first and second questions, and the player has to press Reconnect each time. The ' +
    'test cannot be failed: a wrong answer only prints feedback. The bell ends the paper.',
    '1. Pack four items at the desk, in prompt order: “Pack the notebook”, “Pack the pencil case”, “Pack the ' +
    'used laptop”, “Zip the school bag”. Each pickup shows a toast (“Notebook packed”, and so on).|' +
    '2. Leave the house and walk east to the school gate, then into X-4 and to your seat.|' +
    '3. Answer the three exam questions. When the red drop panel appears, press Reconnect; the paper resumes ' +
    'where it stopped.|' +
    '4. After the bell, press E at “Pack the laptop into your bag”, then leave the classroom and walk out of ' +
    'the gate.||' +
    'Quest (packing): Pack your notebook, pencil case and laptop into your school bag. / Pack the notebook → ' +
    'Pack the pencil case → Pack the used laptop → Zip the school bag|' +
    'Quest (walk): Walk to Classroom X-4 with your bag. / Leave home and walk back to school → Enter ' +
    'Classroom X-4 → Reach your seat|' +
    'Quest (after): Pack the laptop into your bag. / Pack the laptop from your desk / Your laptop|' +
    'Quest (leave): Leave Classroom X-4 and walk out of the school gate. / Use the classroom door, then Walk ' +
    'out of the school gate. / Leave through the gate / School gate at (30, 4)||' +
    'Navigation tip: The four pack targets are all on the desk: notebook at (3.98, -2.13), pencil case at ' +
    '(4.32, -2.13), laptop at (3.9, -2.4), bag at (3.0, -1.25). The laptop is a separate prompt from the bag; ' +
    'players who walk to the door early are sent back by the bag prompt. On the walk, the gate ring is the ' +
    'same one from 1.2.',
    'Mini-game: “Digital Exam - Class X-4”, three multiple-choice questions, no time limit, no failure state; ' +
    'the clock counts up. Two Wi-Fi drops are scripted; after Question 3, press “Hand in and leave” to finish.|' +
    'Calculator: “Storage Capacity Check” (C3) helps with question 1, “Percentage Loss Over Time” (C2) with ' +
    'question 2, and the Battery tools (C1) cover the runtime model behind the exam.');

  AddSub(1, '1.8', 'Results and the moral card',
    'Results and the moral card',
    'Title card “Next Day”. Indah walks back to X-4 and sits at R4-C6 again. Bu Ratna reveals the highest ' +
    'score in the class: “Highest score: Indah Pradipta”, written on the blackboard. Indah thinks of her ' +
    'parents. The card FIN - CHAPTER 1 / The Technological Divide closes the chapter, and a Moral Value card ' +
    'states the chapter’s lesson about expensive facilities not defining anyone’s limit.',
    '1. Walk from home to the gate, into X-4, and to desk R4-C6.|' +
    '2. Read the results scene.|' +
    '3. Read the moral card and press Continue to end the chapter.||' +
    'Quest: Return to Classroom X-4 for the exam results. / Leave home and walk back to school → Enter ' +
    'Classroom X-4 → Sit at desk R4-C6 again||' +
    'Navigation tip: Same route as the exam morning; nothing new is placed in the world. After the moral ' +
    'card the objective card is cleared and Chapter 2 begins inside X-4.',
    'Mini-game: “Moral Value” card only - one Continue button, no question.|Calculator: none.');
end;

{ ------------------------------------------------------------------ }
{ Chapter 2                                                           }
{ ------------------------------------------------------------------ }

procedure LoadChapter2;
begin
  GTitles[2] := 'Chapter 2 — Words That Spread';
  GOverview[2] := NL(
    'Story: The morning after her perfect score, X-4 turns on Indah. Dimas and Rizki mock the second-hand ' +
    'laptop, the whispers follow her down the corridor, and the Class X-4 Study Group turns the mockery into ' +
    'a five-post feed. Her body reacts before her mind does, which is the biology lesson. She walks to the ' +
    'church on the village green, calms down, and a homework reminder from Pak Hendra turns the evening into ' +
    'a physics problem: she has to be home before dark and finish the Pascal’s Law worksheet. She solves the ' +
    'village as a triangle, does the hydraulic calculation at her desk, verifies it on the real apparatus in ' +
    'the science lab, and then a direct message from an unknown sender lands on her tablet. She captures it ' +
    'as evidence, reports it to Bu Sari in the BK room, and the next day the mediation in the staff room ' +
    '(Orientation, Complication, Resolution) ends with two real apologies.|' +
    'Main locations: Classroom X-4, the school corridor, the school yard, the church on the village green, ' +
    'Indah’s house, the science lab, the counselling (BK) room, the staff room.|' +
    'Key characters: Indah Pradipta, Dimas, Rizki, Ayu, Sinta, a Classmate, Bu Ratna, Bu Sari, Pak Hendra.|' +
    'STEM topics: Biology (nervous and endocrine coordination), Mathematics (Law of Cosines and Law of Sines ' +
    'on a real triangle), Physics (Pascal’s Law and connected vessels), English (recount text structure) and ' +
    'digital citizenship.|' +
    'Route (world metres): X-4 → corridor → yard → church (14, 34.012) → dusk walk home (-79, -8.45) → science ' +
    'lab (38, -30.95) → corridor (9, -17.975) → BK room (24.5, -30.95) → next day: school gate → staff room ' +
    '(12.5, -30.95).|' +
    'Calculator help: 2.5 uses Triangle Solver (Cosines + Sines); 2.6 and 2.7 use the Hydraulic Press.|' +
    'Note: the chapter has ten documented beats (2.1 to 2.10).');
  SetLength(GSubs[2], 0);

  AddSub(2, '2.1', 'Classroom X-4: the mockery starts',
    'Classroom X-4: the mockery starts',
    'The chapter opens inside X-4 with Indah already at desk R4-C6. Rizki leads: “No way. Top score in the ' +
    'entire class, on that clunky hand-me-down?” Dimas follows: “Seriously - look at how thick that thing ' +
    'is...” Indah quietly closes the laptop lid. Dimas, Rizki and a Classmate each hold a whisper line if the ' +
    'player walks up to them. The camera releases once the taunts finish.',
    '1. Watch the opening scene (you start seated; no movement is needed).|' +
    '2. Leave the classroom through the west-wall door.||' +
    'Quest: Step out into the school corridor and the yard.|' +
    'Step: Leave Classroom X-4|' +
    'Waypoint: School corridor at (11.5, -17.95)||' +
    'Navigation tip: The interior door on the west wall is the only exit; the window is on your right as you ' +
    'face it. Walking past Dimas or Rizki with E gives an extra taunt line - optional, and it does not ' +
    'change the quest.',
    'Mini-game: none.|Calculator: none.');

  AddSub(2, '2.2', 'The corridor, the feed and the yard',
    'The corridor, the feed and the yard',
    'Behind the classroom door, the corridor runs forty metres east. Whisper lines call out as the player ' +
    'walks (“Must have borrowed the answers.”, “Looks like a fossil on her desk.”, ...). At the east end Ayu ' +
    'stands waiting with the one kind line in the chapter: “Do not listen to them, Indah. You earned every ' +
    'point fairly.” A chat overlay then opens on the Class X-4 Study Group (13 members online) and plays a ' +
    'five-post feed. The narration closes on the physics comparison: a single push inside a connected system ' +
    'does not stay in one spot. The overlay shuts itself and control returns.',
    '1. Walk east along the corridor until the objective clears near the east end (2.2 m).|' +
    '2. Read the feed as it plays; no input is required. Do not close it early - it closes on its own.|' +
    '3. Walk back west to the corridor door at the far end and leave (“Go outside”).|' +
    '4. Cross the yard to the church door.||' +
    'Quest (corridor): Walk the corridor and cross the yard. / Reach the east end of the corridor / Corridor east at (16, 0)|' +
    'Quest (exit): Find some quiet air away from the class. / Walk back to the corridor door / Corridor door at (-19.96, 0)|' +
    'Quest (yard): Find some quiet air away from the class. / Walk out to the school yard / School yard at (15, -8.5)||' +
    'Navigation tip: The corridor is a straight tube; the east end is the far end from the classroom. Coming ' +
    'back, the exit door is the only door in the west wall. The minimap prints “Indoor” here and gives no ' +
    'waypoint dot, so follow the corridor floor back.',
    'Mini-game: “Class X-4 Study Group” chat feed - a reading overlay with a twelve-second dwell per post. ' +
    'Not graded.|Calculator: none.');

  AddSub(2, '2.3', 'The yard: the body answers first',
    'The yard: the body answers first',
    'Standing in the open yard, Indah realises her heart is still racing and her hands will not stay still. ' +
    'The window “How Your Body Reacts to Digital Stress” opens with three tabs - 1 Sensory reception, 2 ' +
    'Central processing, 3 Endocrine response - each with a body paragraph and a signal chain, followed by a ' +
    'matching check.',
    '1. Walk to the yard marker (15, -8.5) and wait for the window to open.|' +
    '2. Read all three tabs, then answer the matching check.|' +
    '3. Press Close the panel, which only unlocks after a correct answer.|' +
    '4. Walk north along Jalan Melati to the church at (14, 34.012) and go in.||' +
    'Quest: Walk to the church at the north end of Jalan Melati.|' +
    'Step: Sit on the last pew and rest|' +
    'Waypoint: Church at (14, 34.012)||' +
    'Navigation tip: The church is the tallest building on the village green, north of the school yard across ' +
    'Jalan Melati. The green ring is suppressed indoors only, so it is visible from the yard.',
    'Mini-game: three reading tabs plus one matching question with three long options. A wrong option prints a ' +
    'hint and can be retried; the panel cannot be closed until the correct sequence is chosen. Re-read the ' +
    'three tabs in order: reception, processing, response.|Calculator: none.');

  AddSub(2, '2.4', 'The church: dusk and the reminder',
    'The church: dusk and the homework reminder',
    'The church is empty and cool. Indah sits on the last pew and her breathing slows. A title card jumps ' +
    '“2 Hours Later...”, the sky moves to dusk, and a chat overlay delivers Pak Hendra’s reminder: the ' +
    'Pascal’s Law worksheet on connected cylinders is due this evening. Indah realises she has to be home ' +
    'before dark, and the tablet map is still open.',
    '1. Walk to the last pew (0, 1.4 in the church) and wait for the scene; a title card then advances time.|' +
    '2. Read the chat overlay and let it close.|' +
    '3. Read the new objective; it points back at the same pew, because the map opens on the tablet you are ' +
    'holding.||' +
    'Quest: Sit on the last pew and let the quiet settle. / Rest at the church pew / Church pew at (0, 1.4)|' +
    'Quest (dusk): Open the digital map on your tablet before leaving. / Study the village map / Tablet map at (0, 1.4)||' +
    'Navigation tip: The last pew is the one nearest the door, not the altar. The doorway is behind you; the ' +
    'altar is at the north end. Nothing new appears in the world at dusk except the sky colour.',
    'Mini-game: chat overlay “Science Project - X-4” with one message. Not graded.|Calculator: none.');

  AddSub(2, '2.5', 'The village triangle: fastest route',
    'The village triangle: the fastest route home',
    'Indah treats the village landmarks as a triangle: Church (A), School Gate (B), and Home (C). The window ' +
    '“Fastest Route Home” displays the formula BC Formula = √(AB² + AC² - 2 × AB × AC × cos(A)) across all ' +
    'five steps. Steps 1–3 use a clean triangle (AB, AC, Angle A, with BC = ?) to pick the right rule for two ' +
    'sides and the included angle, calculate BC, and identify which side pairs with Angle A in the Law of Sines ' +
    'to find Angle B at School Gate (B). Steps 4–5 use isosceles 120°–30°–30° map triangles (with Church (A) at ' +
    '120° and equal sides AB and AC) to estimate BC opposite the widest angle. A wrong click prints a method ' +
    'hint and keeps the same step; there is no penalty and no failure state.',
    '1. After the map objective appears, read Indah’s line and wait for the window.|' +
    '2. Work the five steps in order - use the Triangle Solver in this companion app if you want to check the ' +
    'Law of Cosines and Law of Sines arithmetic.|' +
    '3. Press “Use this route home” to close the window and walk home; the objective turns into a three-metre ' +
    'reach at the front door.||' +
    'Quest: Take the calculated route home before dark.|' +
    'Step: Walk home through Desa Suka Maju|' +
    'Waypoint: Indah house at (-79, -8.45)||' +
    'Navigation tip: The triangle’s corners are the real doors: church at (14, 34.012), school gate at ' +
    '(30, 4), home door at (-79, -8.45). The short route is south-west across the green and the yard, not ' +
    'back along Jalan Melati.',
    'Mini-game: “Fastest Route Home” - five multiple-choice steps in order (1: rule for two sides + included ' +
    'angle; 2: finding BC with the BC Formula; 3: pairing the opposite side with Angle A in the Law of Sines; ' +
    '4 & 5: distance and angle estimation on 120°–30°–30° isosceles map triangles). Remember: in any triangle, ' +
    'the longest side is opposite the widest angle.|' +
    'Calculator: “Triangle Solver (Cosines + Sines)” (C4) for checking BC and Angle B.');

  AddSub(2, '2.6', 'Home: the Pascal’s Law notebook',
    'Home: the Pascal’s Law notebook',
    'Back home, Indah opens the science notebook on her desk. “Pascal’s Law - Hydraulic Lift” shows two ' +
    'cylinders on a tablet drawing with one slider for the push force and one question: what happens to the ' +
    'output force when the area is larger. When she gets it, she copies the calculation into the worksheet ' +
    'and turns in for the night.',
    '1. Walk to the study desk and press E at “Open the science notebook”.|' +
    '2. Drag the force slider, watch the output force change, then answer the multiple-choice question.|' +
    '3. Close the window; the night ends automatically.||' +
    'Quest: Open the science notebook on your desk.|' +
    'Step: Run the Pascal’s Law simulation|' +
    'Waypoint: Notebook at (3.98, -2.13)||' +
    'Navigation tip: The notebook sits beside the pencil case on the study desk; the used laptop is 20 cm ' +
    'away, so make sure the “Open the science notebook” prompt is the one showing before pressing E.',
    'Mini-game: “Pascal’s Law - Hydraulic Lift” - force slider (5 to 40 N), live output force F2 = P × A2, and ' +
    'one question: “If F1 = <value> N, what force lifts the wide plunger?” with four buttons. A wrong press ' +
    'prints feedback and the buttons stay live. Header line: Science project - connected cylinders, pressure ' +
    'transmitted undiminished.|Calculator: “Hydraulic Press (Pascal’s Law)” (C6), including its force table.');

  AddSub(2, '2.7', 'The science lab: verifying the sheet',
    'The science lab: verifying the worksheet',
    'Morning. Indah goes into the science lab and reads the gauge on the real apparatus. Pak Hendra arrives: ' +
    '“Push the narrow plunger and read the gauge - the wide one should tell you what the pressure did.” The ' +
    'same “Pascal’s Law - Hydraulic Lift” window reopens, now attached to the real rig. Afterwards a direct ' +
    'message from an unknown sender arrives on the tablet, and the objective moves to the corridor.',
    '1. Walk to the science-lab door and press E at “Enter the science lab”.|' +
    '2. Inside, walk to the fluid apparatus and wait for the gauge scene.|' +
    '3. Re-run the slider and the question to check the worksheet against the real apparatus, then close.|' +
    '4. Leave the lab, cross the yard, and enter the corridor at (9, -17.975).||' +
    'Quest (lab): Go into the science lab and check your worksheet. / Enter the science lab / Science lab at (38, -30.95)|' +
    'Quest (gauge): Compare the worksheet with the real apparatus. / Read the gauge at the fluid apparatus / Fluid apparatus|' +
    'Quest (corridor): Read the new direct message on your tablet. / Walk into the school corridor / Corridor door at (9, -17.975)||' +
    'Navigation tip: The science lab is the easternmost door on the southern school wall, past the staff room ' +
    'and the BK room. Indoors the waypoint dot disappears; the apparatus is straight ahead of the spawn ' +
    'point, against the west wall bay.',
    'Mini-game: “Pascal’s Law - Hydraulic Lift” (second run, attached to the rig).|' +
    'Calculator: “Hydraulic Press (Pascal’s Law)” (C6). Check that your worksheet agrees with the apparatus.');

  AddSub(2, '2.8', 'The direct message and screenshot',
    'The direct message and the screenshot',
    'In the corridor the tablet opens a Direct Message from “Unknown sender”: “Why do you even go to school ' +
    'here? Just drop out already - you’re way too poor to belong here.” Indah freezes. The overlay prints the ' +
    'instruction “[E] Capture Screenshot Evidence”. When the player presses E (or clicks the button) the ' +
    'evidence is saved with its timestamp and sender; Indah decides to report rather than reply.',
    '1. Enter the corridor from the village side.|' +
    '2. Wait for the message overlay.|' +
    '3. Press E at “[E] Capture Screenshot Evidence”.|' +
    '4. After the overlay closes, walk to the BK room door at (24.5, -30.95) and press E at “Enter the ' +
    'counselling room”.||' +
    'Quest: Walk to the counselling room and report the messages.|' +
    'Step: Enter the BK room|' +
    'Waypoint: Counselling room at (24.5, -30.95)||' +
    'Navigation tip: The corridor door is on the school wall at x = 9; the BK room is further east along the ' +
    'same wall, between the staff room and the science lab. If the overlay is closed before E is pressed, ' +
    'the evidence is not captured and the story continues; re-open the corridor and press E on the prompt.',
    'Mini-game: evidence capture overlay - one button, no question. It is the only timed-in-story input in ' +
    'the chapter.|Calculator: none.');

  AddSub(2, '2.9', 'BK room and the mediation morning',
    'BK room and the mediation morning',
    'Bu Sari is already waiting inside the BK room when the door opens. She hears the report, praises Indah for ' +
    'not retaliating and for keeping clear evidence, and asks her to return after class tomorrow. A “Next ' +
    'Day...” card teleports the player back to the school gate. In the staff room, Bu Ratna, Bu Sari, Dimas ' +
    'and Rizki are already seated at the mediation table. The session opens with context and the group-chat ' +
    'post, and then the “The Story of the Week” card asks which part of a recount names the cause of the ' +
    'conflict. Dimas denies it was more than a joke; Bu Sari’s gentle reply, and Indah’s account of the ' +
    'sleepless nights, turn the denial into two apologies.',
    '1. In the BK room, walk to the chairs and wait for the scene with Bu Sari.|' +
    '2. The next day, walk from the school gate to the staff-room door and enter (“Enter the staff room”).|' +
    '3. Inside, walk to the mediation table (the beacon is on the table itself) and wait for the walk-in.|' +
    '4. Answer the recount question in “The Story of the Week”, then press Close the card.|' +
    '5. Read the apologies and the closing resolution.||' +
    'Quest (BK): Sit with Bu Sari and report what happened. / Take a seat in the counselling room / BK room|' +
    'Quest (return): Return after class tomorrow for the mediation session. / Meet Bu Ratna and Bu Sari in the staff room / Staff room at (12.5, -30.95)|' +
    'Quest (mediation): Go to the staff room for the mediation session. / Walk to the staff room / Staff room|' +
    'Quest (table): Join the mediation session at the table. / Sit at the mediation table / Mediation table at (3.2, 0.4)||' +
    'Navigation tip: The staff room is the westernmost door on the southern school wall. After the “Next ' +
    'Day...” card the player respawns at the school gate, not in the BK room, so the walk is gate → yard → ' +
    'south wall → staff-room door. The mediation table is in the middle of the room.',
    'Mini-game: “The Story of the Week” - three tabs (Orientation, Complication, Resolution), three body ' +
    'paragraphs, and one question: “Check: which part names the cause of the conflict?” A wrong option prints ' +
    'a hint and can be retried; Close the card unlocks only after the correct answer. Re-read the three ' +
    'paragraphs and ask what each one does.|Calculator: none.');

  AddSub(2, '2.10', 'Closing reflection and moral card',
    'Closing reflection and the moral card',
    'In the staff room, Indah reflects on the mediation and the chapter’s lesson. The card FIN - CHAPTER 2 / ' +
    'Words That Spread closes the chapter, followed by a Moral Value card about pressure in closed groups.',
    '1. Listen to the closing thoughts in the staff room.|' +
    '2. Read the Moral Value card and press Continue to proceed to Chapter 3.||' +
    'Quest: Reflect on the mediation in the staff room. / Listen to the closing thoughts / Staff room||' +
    'Navigation tip: Nothing to navigate; this beat plays in place after the mediation.',
    'Mini-game: “Moral Value” card only - one Continue button, no question.|Calculator: none.');
end;

{ ------------------------------------------------------------------ }
{ Chapter 3                                                           }
{ ------------------------------------------------------------------ }

procedure LoadChapter3;
begin
  GTitles[3] := 'Chapter 3 — What We Throw Away';
  GOverview[3] := NL(
    'Story: Three weeks after the mediation the ridge catches fire, and the news fingers damaged lithium ' +
    'batteries as the suspected cause. Indah finds a swollen cell in her own home, boxes it safely, collects ' +
    'the newspaper and the mini science guidebook from the porch, and writes a chemistry report on hazardous ' +
    'compounds. She rides to the Post Office to file it with Pak Sigit, solves the recycling centre’s ' +
    'quadratic ticket for a free laptop tour, packs her old laptop and the battery at home, and rides down ' +
    'Jalan Daur Ulang to Pak Joko’s yard. There she sorts twenty items on a conveyor, identifies Aspergillus ' +
    'niger and bioleaches the metals out of the corroded board, reassembles the case, takes the refurbished ' +
    'machine home, and fights through a manual recovery console - six base conversions, the IPO pipeline and ' +
    'the sticky-note password - to reach the desktop. Monday she brings the working laptop to school, helps ' +
    'Dimas, and teaches the class a workshop on salvage and hazard.|' +
    'Main locations: the village (return), Indah’s house, the Post Office counter (86.05, -6), the sorting ' +
    'tub outside it (86, 0), the recycling yard and the e-waste shed (79, 24.55), Classroom X-4, the school ' +
    'warehouse (56, -38.45), the R4 scrap pile (56, -32).|' +
    'Key characters: Indah Pradipta, Pak Darto, Pak Sigit, Pak Joko, Bu Ratna, Dimas, Rizki, Ayu, Sinta, ' +
    'plus classroom whisper characters.|' +
    'STEM topics: Physics (GLB and GLBB braking, belt kinematics), Informatics (binary/hex conversion, the ' +
    'Input–Process–Output cycle, boot password), Chemistry (hazardous compounds, ionic versus covalent bonds), ' +
    'Biology (fungi, bioleaching), Mathematics (quadratic models of rectangles), plus civic and ' +
    'environmental literacy.|' +
    'Route (world metres): school rack (33, 0.5) → school gate (30, 6.5) → home gate (-79, 6.5) → home door ' +
    '(-79, -8.45) → porch (-78.4, -4.7) → Post Office gate (80, 6.5) → Post counter (86.05, -6) → sorting tub ' +
    '(86, 0) → home → recycling yard end (79, 27) → e-waste shed (79, 24.55) → home → school gate → classroom ' +
    '→ warehouse → scrap pile.|' +
    'Calculator help: 3.1, 3.4, 3.5, 3.6 use Braking Distance; 3.3 uses the Element & Compound Reference; ' +
    '3.4 uses the Quadratic Solver; 3.6 uses the Belt Graph; 3.7 uses the Base Converter and Binary Arithmetic.');
  SetLength(GSubs[3], 0);

  AddSub(3, '3.1', 'The bicycle: ride home',
    'The bicycle: ride home from the school rack',
    'Title card CHAPTER 3 / What We Throw Away. Indah is outside Classroom X-4 on a bright day. Her bicycle ' +
    'stands at the school rack. She takes it and rides home along Jalan Melati; the ride itself is a physics ' +
    'demo about braking distance, and the window is explicit that it cannot be failed.',
    '1. Walk to the bicycle rack at (33, 0.5) - the rack is on the school forecourt, just inside the gate.|' +
    '2. Press E at “Take the bicycle”.|' +
    '3. In the Bike ride window, adjust the four GLBB sliders (Initial position s0, Acceleration a, Velocity ' +
    'limit v_max, Acceleration time t), press Start riding, and slide Acceleration into the negative braking ' +
    'half once it unlocks near the stop line. Press Finish once stopped.|' +
    '4. The ride ends at the home gate; walk to the front door and press E at “Enter home”.||' +
    'Quest (rack): Go to the school bicycle rack and ride your bicycle home. / Take the bicycle from the rack / Bicycle rack at (33, 0.5)|' +
    'Quest (home): Walk inside and put your bag down. / Enter your house / Front door at (-79, -8.45)||' +
    'Navigation tip: The rack is beside the school gate, not inside Wing A. After the ride the player is ' +
    'dropped beside the bicycle at the home gate (-79, 6.5), so the house is straight north along the path.',
    'Mini-game: “Bike ride” (GLBB Physics Demo) - route School gate to home, 109 m. Four sliders control ' +
    's = s0 + v0·t + ½·a·t²: pedal for t seconds, then coast, and brake using the negative half of the ' +
    'Acceleration slider when it unlocks near the STOP LINE (target: within ±3 m). Missing resets to 0 m; ' +
    'story progress does not depend on this demo.|' +
    'Calculator: “GLB / GLBB Braking Distance” (C7) to estimate stopping distance and braking time.');

  AddSub(3, '3.2', 'Home: the swollen battery and news',
    'Home: the swollen battery and the news report',
    'Pak Darto is dozing through the afternoon news. He wakes and tells Indah to put the swollen battery ' +
    'somewhere safe. She smells something sharp and sweet, finds that the old laptop battery is bulging out ' +
    'of its casing, and the television reports a forest fire on the ridge suspected to come from damaged ' +
    'electronics. The reporter explains that researchers are handing out newspapers and mini science ' +
    'guidebooks so every household can identify hazardous compounds. Indah boxes the cell in a vented metal ' +
    'box and moves it to the porch.',
    '1. Read the home scene (Pak Darto, the smell, the battery, the TV report).|' +
    '2. The battery is boxed automatically and the item “Swollen battery” appears in the backpack.|' +
    '3. Walk to the front door and go outside.||' +
    'Quest: Step outside the front door for the newspaper delivery.|' +
    'Step: Go to the front door|' +
    'Waypoint: Front door at (-79, -8.45)||' +
    'Navigation tip: The front door is across the room from the study desk; the porch and the path are ' +
    'outside it, and the delivery lands on the porch spots at (-78.95, -4.55) and (-78.05, -4.75).',
    'Mini-game: none.|Calculator: none.');

  AddSub(3, '3.3', 'The porch delivery and chemistry',
    'The porch delivery and the chemistry report',
    'Two paper props glow on the path - the newspaper and the mini science guidebook. The player has a ' +
    '600-second window to pick them up. Wander more than 26 m away and Indah complains (“I need to grab the ' +
    'newspaper first!”); let the timer run out and a news alert says the fire has spread overnight, the run ' +
    'resets to the home scene and the porch delivery is offered again. Once collected, both props and their ' +
    'gold rings are removed and the quest updates immediately to take them inside. At the study desk, the ' +
    '“Chemistry Interactive Lab” opens with three tabs:|' +
    '1. Periodic Table & Properties: explore Periods 1–3 main-group elements; the Element Inspector shows all ' +
    '6 required attributes (Atomic Number, Electron Configuration, Valence Electrons, Group, Period, and ' +
    'Periodic Properties: Atomic Radius, Ionization Energy, Electronegativity).|' +
    '2. Ionic & Covalent Bonds (Lewis): simulate electron transfer in ionic bonds (NaCl, LiF, Li2O) and ' +
    'shared electron pairs in covalent bonds (H2O, CH4, SiO2), switching between Step 1 (Valence Atoms) and ' +
    'Step 2 (Lewis Bond Structure).|' +
    '3. Everyday Products & Fire Check: inspect everyday-life product compounds (table salt, drinking water, ' +
    'glass & microchips, lithium battery material, household cooking fuel, fire extinguisher & soda) and ' +
    'complete the three household fire-hazard questions.|' +
    'A wrong pick prints “Not that one. Read the household clue again and try another answer.” and keeps the ' +
    'question open.',
    '1. Step off the porch and press E at “Pick up the newspaper and guidebook” before the ten minutes are gone.|' +
    '2. Walk back inside to the study desk and press E at “Open the newspaper and guidebook”.|' +
    '3. Explore Tab 1 (Periodic Table & Properties) and Tab 2 (simulate at least one Ionic and one Covalent ' +
    'bond with Lewis structures).|' +
    '4. Open Tab 3, review the everyday-life product compounds, answer the three fire-hazard checks (Next ' +
    'question between them), and press Close report at the end.||' +
    'Quest (porch): Collect the delivered newspaper and Mini Science Guidebook from the porch. / Pick up the delivery / Porch at (-78.4, -4.7)|' +
    'Quest (return): Take the newspaper and the guidebook back inside your house. / Go back inside the house / Front door at (-79, -8.45)|' +
    'Quest (desk): Analyze the fire compounds at your study desk. / Open the newspaper and the guidebook / Study desk at (3.98, -2.13)||' +
    'Navigation tip: The two items sit on the path just south of the porch, side by side, each with a soft ' +
    'gold ring. The timer stops when you pick up; nothing else in the chapter is time-limited in this way. ' +
    'The study desk is the same one from Chapters 1 and 2, east wall of the living room.',
    'Mini-game: “Chemistry Interactive Lab” - Periodic Table explorer, Ionic & Covalent Lewis bond simulator, ' +
    'everyday-life product compounds, and three multiple-choice fire checks. A wrong answer does not advance; ' +
    'a correct answer disables the options and reveals the reason.|' +
    'Calculator: “Element & Compound Reference” (C11) lets you look up each element’s 6 properties and each ' +
    'compound’s bond type and everyday product. Deciding which compound is the household hazard is your job.');

  AddSub(3, '3.4', 'The Post Office and the ticket',
    'The Post Office and the ticket',
    'Indah rides from home to the Post Office - the first of the graded-first rides of the chapter, “Home to ' +
    'Post Office”, 159 m. Pak Sigit greets her, takes the chemical report, and hands her a fresh newspaper ' +
    'whose headline reads “E-WASTE FIRE SPREADS THROUGH REGENCY FOREST”. A ticket inside advertises a free ' +
    'refurbished laptop at the new recycling centre for visitors who solve a puzzle: two rectangles, four ' +
    'digits, the lengths in order. At the sorting tub she works the ticket: two quadratic models, ' +
    'x(x - 3) = 10 and x(x - 1) = 12, a choice of root pair for each, and four digit pickers for P1 length, ' +
    'P1 width, P2 length, P2 width. Check code compares the four digits and both root pairs.',
    '1. Ride to the Post Office (4-slider GLBB Bike ride), then walk to the counter and press E at ' +
    '“Submit the report to Pak Sigit”.|' +
    '2. After the scene, walk to the sorting tub at (86, 0) and wait for the ticket window.|' +
    '3. Pick the correct root pair for Problem 1 and Problem 2 (option 0 in each list is “Choose a root ' +
    'pair”), set the four digits, press Check code.|' +
    '4. When the ticket unlocks, press Close and follow the next objective.||' +
    'Quest (ride): Ride east along Jalan Melati and submit the report at the Post Office. / Ride to the Post Office / Post Office at (80, 6.5)|' +
    'Quest (counter): Submit the chemical report to Pak Sigit at the counter. / Talk to Pak Sigit / Post counter at (86.05, -6)|' +
    'Quest (ticket): Solve the quadratic ticket to unlock the free laptop tour. / Study the ticket code / Sorting tub at (86, 0)||' +
    'Navigation tip: The Post Office is at the far east end of Jalan Melati (zone R5). Pak Sigit stands at ' +
    'the side counter at (84.4, -6); the sorting tub is the blue tub in the paved yard, north of the counter. ' +
    'The ticket window can be closed only after the code is accepted - a wrong code prints “Hmm... I should ' +
    'double-check that.” and keeps it open.',
    'Mini-game: “Entrance ticket” (two quadratic problems, root-pair pickers, four digit pickers, Check code). ' +
    'A wrong code, or a missing or wrong root pair, blocks the unlock. The ticket reads its digits in order, ' +
    'longer side first.|' +
    'Calculator: “Quadratic Solver” (C9) for the roots, and “GLB / GLBB Braking Distance” (C7) for the ride.');

  AddSub(3, '3.5', 'Packing and the ride to the yard',
    'Packing and the ride to the recycling yard',
    'Indah rides home from the Post Office (“Post Office to home”, 159 m), goes inside and packs the swollen ' +
    'cell and the old laptop at the study desk. The laptop prop disappears from the desk. She then rides down ' +
    'the Jalan Daur Ulang spur (“Home to recycling yard”, 159.32 m) and arrives at the yard, where Pak Joko ' +
    'greets her: “So you are the student with the ticket. Gloves on before you touch anything in here.”',
    '1. Ride home and enter the house.|' +
    '2. At the study desk press E at “Pack the old laptop and the battery box”.|' +
    '3. Ride again from the home gate to the recycling yard end.|' +
    '4. Walk to the shed door at (79, 24.55) and press E at “Enter the e-waste shed”.||' +
    'Quest (ride home): Ride home and pack the old laptop and the battery box for the recycling centre. / Ride home to pack / Home at (-79, 6.5)|' +
    'Quest (enter): You are home. Go inside and pack the laptop and battery box. / Enter your house / Front door|' +
    'Quest (desk): Pack the old laptop and the boxed battery at your desk. / Pack up at your desk / Study desk at (3.9, -2.4)|' +
    'Quest (ride out): Ride down the Jalan Daur Ulang spur to the recycling centre. / Ride to the recycling yard / Recycling yard at (79, 27)|' +
    'Quest (shed): Enter the e-waste shed and meet Pak Joko. / Enter the e-waste shed / E-waste shed at (79, 24.55)||' +
    'Navigation tip: Jalan Daur Ulang runs south from Jalan Melati at the east end of the map; the yard end ' +
    'is at z = +27. The shed door is the wide 3.2 m opening directly north of the yard end.',
    'Mini-game: “Bike ride” twice (Post Office to home, Home to recycling yard).|' +
    'Calculator: “GLB / GLBB Braking Distance” (C7).');

  AddSub(3, '3.6', 'The belt, the mould, the rebuilt case',
    'The belt, the mould and the rebuilt case',
    'Three stations in the shed, one after another:|' +
    '1. Conveyor. Pak Joko: “Twenty things on that belt. Hazard bin on the left, safe bin on the right. Three ' +
    'mistakes and we start over.” The player sorts ten hazardous and ten safe items, keyed A for the left ' +
    '(hazard) bin and D for the right (safe) bin, with five seconds per item. A side panel plots the belt ' +
    'motor: “Belt motor: GLB at 0.8 m/s, then GLBB while it re-accelerates”.|' +
    '2. Microscope. “Damp boards and dead machines”. Two slides - Slide 1 - Rhizopus and Slide 2 - ' +
    'Aspergillus niger - then the question of which fungus can recover copper and gold, and a follow-up on ' +
    'how to treat the mould. A Drip culture button runs the bioleach.|' +
    '3. Workbench. Name the key material of each recovered part (four dropdowns + Verify materials), then ' +
    'click the four parts in the order the case closes (CaseBottom, PCB, Ports, CaseTop). A wrong part ' +
    'resets the order to the bottom shell.',
    '1. At the conveyor marker (0, 1.2) press E at “Start the conveyor belt”.|' +
    '2. Sort all twenty items with A and D; a wrong key or a five-second timeout counts one mistake out of ' +
    'three. Press Leave the belt only after “Clean run. Twenty of twenty sorted.”|' +
    '3. Walk to the microscope at (3.4, 0) and wait for the mould window.|' +
    '4. Answer the fungus and treatment questions, press Drip culture, verify the four materials, assemble ' +
    'the case, Close report.|' +
    '5. Collect the refurbished laptop, then ride home at dusk (“Recycling yard to home”) and enter the house.||' +
    'Quest (conveyor): Sort twenty items on the conveyor into the hazard and safe bins. / Work the conveyor belt / Conveyor at (0, 1.2)|' +
    'Quest (microscope): Compare the mould slides at the microscope. / Use the microscope / Microscope at (3.4, 0)|' +
    'Quest (dusk): Ride home as the workshop closes for the night. / Ride home at dusk / Home at (-79, 6.5)|' +
    'Quest (enter): You are home at dusk. Go inside and check the refurbished laptop. / Enter your house / Front door||' +
    'Navigation tip: The conveyor is the long bench in the middle of the shed with the two bins on its right ' +
    '(5.35, 0.2); the microscope is the bench on the east wall; the rebuilt case sits on the west workbench. ' +
    'All three are inside the e-waste shed with Pak Joko (who turns to follow Indah around the room), so do ' +
    'not leave the shed between them.',
    'Mini-game: three graded windows - “Belt sorting”, “Damp boards and dead machines”, and the bike ride. ' +
    'Use the household chemistry you learned in 3.3 when sorting.|' +
    'Calculator: “Belt Speed and Position Graph” (C8) for the belt motor graph, “GLB / GLBB Braking Distance” ' +
    '(C7) for the ride, and “Element & Compound Reference” (C11) for materials and compounds.');

  AddSub(3, '3.7', 'The refurbished laptop: recovery',
    'The refurbished laptop: manual recovery',
    'At home, Indah opens the refurbished laptop and it drops into a cream-bordered stop screen offering ' +
    'manual recovery. The window “Manual recovery” states the task: “POST and UEFI passed, then the system ' +
    'stopped. Clear six quick conversions, order the pipeline, and reboot.” Each attempt is written into the ' +
    'open notebook beside her as an IPO log line. Six conversions follow, then the Input–Process–Output ' +
    'pipeline, then the boot password on a sticky note.',
    '1. At the study desk press E at “Open the refurbished laptop” (the player is moved east of the desk so ' +
    'the screen stays visible).|' +
    '2. Clear the six challenges. A wrong answer allows one retry on the same challenge; a second wrong ' +
    'answer in a row steps back one challenge.|' +
    '3. Click the pipeline stages in order.|' +
    '4. Choose the boot password from the dropdown and press Enter password.|' +
    '5. After the desktop loads, read the closing lines, step outside if indoors, and read the title card ' +
    '“Monday Morning” / “Back to school”.||' +
    'Quest (laptop): Open the refurbished laptop on your desk. / Press the power button / Study desk at (3.9, -2.4)|' +
    'Quest (Monday): Monday morning. Bring the refurbished laptop back to your classroom. / Go to school / School at (30, 6.5)||' +
    'Navigation tip: This is the last scene in the house. The next objective is the school gate at (30, 6.5); ' +
    'the classroom door is further south at (11.5, -17.95). The window closes itself when the password is ' +
    'accepted.',
    'Mini-game: “Manual recovery” - six conversions, a three-step pipeline and a password.|' +
    'Calculator: “Base Converter” (C10a) with its division ladder, and “Binary Arithmetic” (C10b) for the ' +
    'column add and subtract. Remember to type digits only, with no 0b or 0x prefix.');

  AddSub(3, '3.8', 'Monday: classroom, workshop, scrap',
    'Monday: classroom, warehouse workshop, scrap pile',
    'Monday morning Indah carries the refurbished laptop to X-4. Before the bell, Dimas brings a tablet that ' +
    'will not charge; she checks the port, swaps the swollen cell for a safe one, and the class takes her ' +
    'seriously for the first time. She takes the class to the school warehouse for a workshop: Ayu, Dimas, ' +
    'Rizki and Sinta each join in with their own line, and Dimas, now sorry, asks whether the capacitor or ' +
    'the board is what killed the device. The class then moves to the R4 scrap pile to finish the morning ' +
    'workshop, and the scene fades on a wide shot of the school and the village.',
    '1. Walk to the school gate, into the classroom and to your seat (the same seat as Chapters 1 and 2).|' +
    '2. Walk to the warehouse door at (56, -38.45) and press E at “Enter the warehouse”.|' +
    '3. Walk onto the workshop mat at (0.4, -1.6 in the warehouse) and wait for the circle scene; talk to ' +
    'Ayu, Dimas, Rizki or Sinta afterwards with E if you want the extra lines (they turn toward Indah when ' +
    'you approach).|' +
    '4. Leave the warehouse and walk to the scrap pile at (56, -32).||' +
    'Quest (class): Monday morning. Bring the refurbished laptop back to your classroom. / Sit at your desk / Classroom - then Enter Classroom X-4 / Classroom X-4 at (11.5, -17.95)|' +
    'Quest (warehouse): Take the class to the school warehouse for the workshop. / Enter the school warehouse / Warehouse at (56, -38.45)|' +
    'Quest (mat): Join the workshop circle in the school warehouse. / Stand on the workshop mat / Workshop mat at (0.4, -1.6)|' +
    'Quest (scrap): Take the class to the R4 scrap pile and finish the morning workshop. / Meet the class at the scrap yard / Scrap yard at (56, -32)||' +
    'Navigation tip: The warehouse door is the wide 6 m door in the southern school wall, further east than ' +
    'the science lab. The workshop mat is only two metres inside the door - the trigger radius is ' +
    'deliberately tight, so walk to the mat before stopping. The scrap pile is outside, north of the ' +
    'warehouse door.',
    'Mini-game: none; this beat is story and optional NPC lines.|Calculator: none.');

  AddSub(3, '3.9', 'Ending: moral value and credits',
    'Ending: moral value and credits',
    'The card FIN - CHAPTER 3 / What We Throw Away appears. The closing narration states the chapter’s ' +
    'moral - limitations are the beginning of learning, empathy and innovation - and a Moral Value card holds ' +
    'it. The credits overlay follows and the save is marked complete.',
    '1. Read the closing narration.|' +
    '2. Press Continue on the Moral Value card.|' +
    '3. Read the credits to the end.||' +
    'Quest: none - the objective card is cleared.||' +
    'Navigation tip: Nothing to navigate; the ending is on rails.',
    'Mini-game: “Moral Value” card only.|Calculator: none.');
end;

initialization
  LoadChapter1;
  LoadChapter2;
  LoadChapter3;

end.
