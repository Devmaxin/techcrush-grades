# Techcrush Student Grades Smart Contract

A transparent student-grading system for Techcrush, built with Solidity and
[Foundry](https://book.getfoundry.sh/). Tutors record student scores on-chain,
and every student can check their own result.

Completed from the starter codebase at
[olahamid/TC10Grades](https://github.com/olahamid/TC10Grades/tree/main/src)
(`TechcrushActors` + `TechcrushGrades`).

## How it works

- **Techcrush organisation** (the deployer) adds and removes tutors.
- **Tutors** create student records and record scores.
- **Students** view their own score and pass status, and can request a re-grade.
- A student **passes automatically when their score is above 65**
  (65 itself does not pass). Scores must be between 0 and 100.

## Contracts

### `src/TechcrushActor.sol` — `TechcrushActors`

| Function | Who | What it does |
| --- | --- | --- |
| `addTutors(address)` | Org | Grant tutor access |
| `removeTutor(address)` | Org | Revoke tutor access |
| `getTutors()` | Anyone | List currently active tutors *(new)* |

### `src/TechcrushGrades.sol` — `TechcrushGrades`

| Function | Who | What it does |
| --- | --- | --- |
| `createStudent(string, address)` | Tutor | Create a student record |
| `recordStudentScores(address, uint256)` | Tutor | Record a score; sets `hasPassed = score > 65` automatically |
| `viewGrade()` | Student | View your own score and `hasPassed` status |
| `removeStudent(address)` | Tutor | Delete a student record *(new)* |
| `updateStudentName(address, string)` | Tutor | Correct a student's name *(new)* |
| `requestRegrade()` | Student | Flag your score for re-grading; cleared when a new score is recorded *(new)* |

## What was completed

1. `recordStudentScores` sets `hasPassed` automatically — `true` above 65,
   otherwise `false`.
2. `viewGrade()` returns the caller's own score and pass status.
3. New functions added: `removeStudent`, `updateStudentName`,
   `requestRegrade`, and `getTutors`.
4. Fixes needed to make the starter work at all: the organisation address
   was never assigned (now set in the constructor), `createStudent` never
   stored the student (now it does), plus events, zero-address/empty-name
   checks, and a 0–100 score range check.

## Build and test

```bash
forge build
forge test
```

The tests in `test/TechcrushGrades.t.sol` cover the pass boundary
(65 fails, 66 passes), score updates flipping the result, access control,
and each new function. They use a minimal cheatcode interface, so no
external dependencies need to be downloaded.
