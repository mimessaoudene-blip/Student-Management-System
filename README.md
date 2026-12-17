# Student-Management-System
A Pascal-based student management system

Student Management System

A student management application developed using Free Pascal. This project provides a structured way to manage students, academic subjects, grades, weighted averages, and class statistics.

Features

1. Student Management

- Add new students.
- Display all students.
- Search for students by ID.
- Modify student information.
- Delete students and their associated grades.

2. Subject Management

- Add academic subjects.
- Display and search subjects.
- Modify subject information.
- Delete subjects and their associated grades.
- Assign coefficients to subjects.

3. Grade Management

- Add grades for students.
- Display all grades.
- Search grades by student.
- Modify and delete grades.
- Validate grades between 0 and 20.
- Prevent duplicate grades for the same student and subject.

4. Averages and Sorting

- Calculate weighted averages.
- Sort students in ascending or descending order.
- Handle students without grades.

5. Statistics

- Count students, subjects, and grades.
- Calculate the class average.
- Identify the highest and lowest student averages.
- Count successful and failed students.
- Calculate the class success rate.

Weighted Average Formula

The application calculates weighted averages using the following formula:

Weighted Average = Σ(Grade × Coefficient) / Σ(Coefficient)

Technologies and Concepts

- Language: Pascal
- Compiler: Free Pascal
- Records
- Dynamic Arrays
- Procedures and Functions
- Loops and Conditional Statements
- Searching and Sorting Algorithms
- File Handling

Data Storage

The application uses three text files:

- "students.txt" — Student information.
- "subjects.txt" — Subject information and coefficients.
- "grades.txt" — Student grades.

How to Run

1. Install Free Pascal.
2. Download or clone this repository.
3. Open "StudentManagementSystem.pas".
4. Compile and run the program.

Project Purpose

This project was developed to practice programming fundamentals, data organization, modular programming, and file handling through a practical academic management application.

---

Language: Pascal
Project Type: Educational / Academic Management System

## Author

Created and developed by **Mohamed Imessaoudene**.

Computer Science Student | ESI-SBA, Algeria.