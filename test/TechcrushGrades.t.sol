// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {TechcrushGrades} from "../src/TechcrushGrades.sol";

/// @dev Minimal cheatcode interface so the tests need no external
///      dependencies (no forge-std download required).
interface Vm {
    function prank(address msgSender) external;
    function expectRevert(bytes4 revertData) external;
}

contract TechcrushGradesTest {
    Vm internal constant vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);

    TechcrushGrades internal grades;

    address internal tutor = address(0x7A70);
    address internal student = address(0x57AD);
    address internal stranger = address(0xBEEF);

    function setUp() public {
        grades = new TechcrushGrades(); // test contract is the org
        grades.addTutors(tutor);
    }

    function _createStudent() internal {
        vm.prank(tutor);
        grades.createStudent("Ada Lovelace", student);
    }

    // --- Task 1a: hasPassed is automatic above 65 --------------------

    function testScoreAbove65Passes() public {
        _createStudent();
        vm.prank(tutor);
        grades.recordStudentScores(student, 66);

        vm.prank(student);
        (uint256 score, bool hasPassed) = grades.viewGrade();
        require(score == 66, "score mismatch");
        require(hasPassed, "66 should pass");
    }

    function testScore65DoesNotPass() public {
        _createStudent();
        vm.prank(tutor);
        grades.recordStudentScores(student, 65);

        vm.prank(student);
        (, bool hasPassed) = grades.viewGrade();
        require(!hasPassed, "65 is not above 65, should not pass");
    }

    function testScoreBelow65FailsAndUpdateFlipsResult() public {
        _createStudent();
        vm.prank(tutor);
        grades.recordStudentScores(student, 40);

        vm.prank(student);
        (, bool hasPassed) = grades.viewGrade();
        require(!hasPassed, "40 should fail");

        vm.prank(tutor);
        grades.recordStudentScores(student, 90);

        vm.prank(student);
        (uint256 score, bool passedNow) = grades.viewGrade();
        require(score == 90 && passedNow, "updated score should pass");
    }

    function testScoreAbove100Reverts() public {
        _createStudent();
        vm.prank(tutor);
        vm.expectRevert(TechcrushGrades.InvalidScore.selector);
        grades.recordStudentScores(student, 101);
    }

    // --- Task 1b: viewGrade -------------------------------------------

    function testViewGradeRevertsForUnknownStudent() public {
        vm.prank(stranger);
        vm.expectRevert(TechcrushGrades.StudentNotFound.selector);
        grades.viewGrade();
    }

    function testOnlyTutorCanRecordScores() public {
        _createStudent();
        vm.prank(stranger);
        vm.expectRevert(TechcrushGrades.NotTutor.selector);
        grades.recordStudentScores(student, 80);
    }

    function testDuplicateStudentReverts() public {
        _createStudent();
        vm.prank(tutor);
        vm.expectRevert(TechcrushGrades.StudentCreatedAlready.selector);
        grades.createStudent("Ada Again", student);
    }

    // --- Task 2: new functions ----------------------------------------

    function testRemoveStudent() public {
        _createStudent();
        vm.prank(tutor);
        grades.removeStudent(student);

        vm.prank(student);
        vm.expectRevert(TechcrushGrades.StudentNotFound.selector);
        grades.viewGrade();
    }

    function testUpdateStudentName() public {
        _createStudent();
        vm.prank(tutor);
        grades.updateStudentName(student, "Ada King");

        (string memory name,,,,,) = grades.studentFiles(student);
        require(keccak256(bytes(name)) == keccak256(bytes("Ada King")), "name not updated");
    }

    function testRequestRegradeClearedByNewScore() public {
        _createStudent();
        vm.prank(tutor);
        grades.recordStudentScores(student, 50);

        vm.prank(student);
        grades.requestRegrade();
        (,,,,, bool requested) = grades.studentFiles(student);
        require(requested, "regrade flag not set");

        vm.prank(tutor);
        grades.recordStudentScores(student, 75);
        (,,,,, bool stillRequested) = grades.studentFiles(student);
        require(!stillRequested, "regrade flag should clear on new score");
    }

    function testGetTutorsListsActiveTutorsOnly() public {
        address tutor2 = address(0x7A71);
        grades.addTutors(tutor2);
        grades.removeTutor(tutor);

        address[] memory active = grades.getTutors();
        require(active.length == 1, "expected one active tutor");
        require(active[0] == tutor2, "wrong active tutor");
    }

    function testOnlyOrgCanAddTutors() public {
        vm.prank(stranger);
        vm.expectRevert(bytes4(keccak256("wrongOrgCaller()")));
        grades.addTutors(stranger);
    }
}
