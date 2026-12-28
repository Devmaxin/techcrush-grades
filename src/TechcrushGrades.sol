// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {TechcrushActors} from "./TechcrushActor.sol";

/// @title TechcrushGrades
/// @notice Transparent student grading for Techcrush.
/// @dev Tutors create student records and record scores. A student
///      passes automatically when their score is above 65.
///      Students can view their own score and pass status.
contract TechcrushGrades is TechcrushActors {
    /// @notice Scores strictly above this mark count as a pass.
    uint256 public constant PASS_MARK = 65;

    /// @notice Maximum valid score.
    uint256 public constant MAX_SCORE = 100;

    struct Student {
        string name;
        address student;
        uint256 score;
        bool hasPassed;
        bool studentCreated;
        bool regradeRequested;
    }

    /// @notice Student record by student account address.
    mapping(address => Student) public studentFiles;

    error StudentCreatedAlready();
    error StudentNotFound();
    error NotTutor();
    error InvalidScore();
    error EmptyName();
    error RegradeAlreadyRequested();

    event StudentCreated(address indexed student, string name);
    event ScoreRecorded(address indexed student, uint256 score, bool hasPassed);
    event StudentRemoved(address indexed student);
    event StudentNameUpdated(address indexed student, string name);
    event RegradeRequested(address indexed student);

    modifier onlyTutor() {
        if (!m_tutors[msg.sender]) revert NotTutor();
        _;
    }

    /// @notice Create a student record. Only a tutor can call this.
    function createStudent(string memory _name, address studentAccount) public onlyTutor {
        if (studentAccount == address(0)) revert zeroAddress();
        if (bytes(_name).length == 0) revert EmptyName();
        if (studentFiles[studentAccount].studentCreated) {
            revert StudentCreatedAlready();
        }

        studentFiles[studentAccount] = Student({
            name: _name,
            student: studentAccount,
            score: 0,
            hasPassed: false,
            studentCreated: true,
            regradeRequested: false
        });

        emit StudentCreated(studentAccount, _name);
    }

    /// @notice Record (or update) a student's score. Only a tutor can call this.
    /// @dev `hasPassed` is set automatically: true when the score is
    ///      above 65, otherwise false. Recording a new score also
    ///      clears any pending re-grade request.
    function recordStudentScores(address studentAccount, uint256 _score) public onlyTutor {
        Student storage student = studentFiles[studentAccount];
        if (!student.studentCreated) revert StudentNotFound();
        if (_score > MAX_SCORE) revert InvalidScore();

        student.score = _score;
        student.hasPassed = _score > PASS_MARK;
        student.regradeRequested = false;

        emit ScoreRecorded(studentAccount, _score, student.hasPassed);
    }

    /// @notice View your own score and pass status.
    /// @return score The caller's recorded score.
    /// @return hasPassed Whether the caller passed (score above 65).
    function viewGrade() public view returns (uint256 score, bool hasPassed) {
        Student storage student = studentFiles[msg.sender];
        if (!student.studentCreated) revert StudentNotFound();

        return (student.score, student.hasPassed);
    }

    // ------------------------------------------------------------------
    // New functions added to extend the project
    // ------------------------------------------------------------------

    /// @notice Remove a student record. Only a tutor can call this.
    function removeStudent(address studentAccount) public onlyTutor {
        if (!studentFiles[studentAccount].studentCreated) {
            revert StudentNotFound();
        }

        delete studentFiles[studentAccount];

        emit StudentRemoved(studentAccount);
    }

    /// @notice Correct a student's name. Only a tutor can call this.
    function updateStudentName(address studentAccount, string memory _name) public onlyTutor {
        Student storage student = studentFiles[studentAccount];
        if (!student.studentCreated) revert StudentNotFound();
        if (bytes(_name).length == 0) revert EmptyName();

        student.name = _name;

        emit StudentNameUpdated(studentAccount, _name);
    }

    /// @notice Request a re-grade of your own score.
    /// @dev The flag is cleared automatically when a tutor records a
    ///      new score for the student.
    function requestRegrade() public {
        Student storage student = studentFiles[msg.sender];
        if (!student.studentCreated) revert StudentNotFound();
        if (student.regradeRequested) revert RegradeAlreadyRequested();

        student.regradeRequested = true;

        emit RegradeRequested(msg.sender);
    }
}
