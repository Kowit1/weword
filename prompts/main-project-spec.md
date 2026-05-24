You are a senior mobile engineer and system architect.

Build a cross-platform mobile application for personal English vocabulary learning and review.

Platform requirements:

* iOS
* Android

Tech stack:

* Framework: Flutter
* Language: Dart
* Architecture: Clean Architecture + MVVM
* Authentication: Firebase Authentication
* Cloud database: Firebase Firestore
* Local storage: Hive
* State management: Riverpod
* Networking: Dio
* Dependency injection: GetIt
* Package manager: pub

Main app purpose:

This app is NOT a dictionary app.

The purpose is to create a personal vocabulary library containing words the user has already learned and wants to review repeatedly.

The app should focus on retention and review through game mechanics.

Main features:

1. Authentication

Requirements:

* Register
* Login
* Persistent session
* Logout

2. Add Vocabulary

Flow:

User enters a word:

Example:

light

Do NOT automatically save all meanings.

Instead:

Step 1:
Query dictionary API.

Step 2:
Show all available meanings.

Step 3:
Allow user to select only meanings they already learned.

Step 4:
Save only selected meanings.

Example:

Word:
light

Available meanings:

Meaning 1
Thai Meaning: แสง
English Definition:
the natural agent that makes things visible
Part of Speech:
noun

Meaning 2
Thai Meaning: จุดไฟ
English Definition:
to cause something to start burning
Part of Speech:
verb

Meaning 3
Thai Meaning: เบา
English Definition:
weighing little
Part of Speech:
adjective

Selected:

✓ แสง

Only selected meanings should be saved.

3. Data model requirements

A word can have multiple meanings.

Do NOT design:

1 word = 1 meaning

Use:

Word
→ Meaning 1
→ Meaning 2
→ Meaning 3

Each meaning must contain:

* Thai meaning
* English definition
* Part of speech

4. Vocabulary Library

Display saved words grouped by vocabulary.

Example:

light
- แสง (noun)

5. Quiz Game

Generate questions from meanings, not directly from words.

Support:

Mode A:
Word → Thai Meaning

Mode B:
Thai Meaning → Word

Mode C:
Word → English Definition

Mode D:
English Definition → Word

Requirements:

* 4 choices per question
* Randomize options
* Avoid duplicate answers

6. Fill Missing Letters Game

Show:

* Meaning
* Partially hidden word

Example:

Meaning:
ละทิ้ง

Word:
a _ a n d _ n

Difficulty:

Easy:
Reveal many letters

Medium:
Reveal fewer letters

Hard:
Reveal very few letters

7. Offline behavior

Requirements:

* Cache vocabulary locally with Hive
* Allow review without internet
* Sync with Firestore when online

8. Coding requirements

Requirements:

* Production-quality code
* Modular architecture
* Small reusable widgets
* Avoid giant files
* Proper folder structure
* Clear comments for important logic
* Explain major design decisions
* Separate UI and business logic
* Use repositories and services correctly

Do NOT immediately generate all source files.

Start with:

1. Project folder structure
2. App architecture diagram
3. Data models
4. Firestore schema
5. Navigation flow
6. Package list
7. Development roadmap

Think carefully before implementation.
