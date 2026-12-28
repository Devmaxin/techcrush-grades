// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

/// @title TechcrushActors
/// @notice Manages the Techcrush organisation account and its tutors.
/// @dev Completed from the Techcrush Student Grades starter codebase:
///      the organisation is now set in the constructor (it was never
///      assigned in the starter, so no tutor could ever be added),
///      the tutor list is maintained, and events/zero-address checks
///      were added.
contract TechcrushActors {
    /// @notice The Techcrush organisation account (deployer).
    address public techCrushORG;

    /// @notice All tutors ever added (removed tutors stay in the list
    ///         with `m_tutors[tutor] == false`; see `getTutors`).
    address[] public arr_tutors;

    /// @notice Whether an address is currently an active tutor.
    mapping(address => bool) public m_tutors;

    error wrongOrgCaller();
    error tutorAdded();
    error tutorRemoved();
    error zeroAddress();

    event TutorAdded(address indexed tutor);
    event TutorRemoved(address indexed tutor);

    constructor() {
        techCrushORG = msg.sender;
    }

    modifier onlyOrg() {
        if (msg.sender != techCrushORG) revert wrongOrgCaller();
        _;
    }

    /// @notice Add a tutor. Only the organisation can call this.
    function addTutors(address _tutorAccount) public onlyOrg {
        if (_tutorAccount == address(0)) revert zeroAddress();
        if (m_tutors[_tutorAccount]) revert tutorAdded();

        m_tutors[_tutorAccount] = true;
        arr_tutors.push(_tutorAccount);

        emit TutorAdded(_tutorAccount);
    }

    /// @notice Remove a tutor's access. Only the organisation can call this.
    function removeTutor(address _tutorAccount) public onlyOrg {
        if (!m_tutors[_tutorAccount]) revert tutorRemoved();

        m_tutors[_tutorAccount] = false;

        emit TutorRemoved(_tutorAccount);
    }

    /// @notice List the currently active tutors.
    /// @dev New function added to extend the project.
    function getTutors() public view returns (address[] memory activeTutors) {
        uint256 count = 0;
        for (uint256 i = 0; i < arr_tutors.length; i++) {
            if (m_tutors[arr_tutors[i]]) count++;
        }

        activeTutors = new address[](count);
        uint256 index = 0;
        for (uint256 i = 0; i < arr_tutors.length; i++) {
            if (m_tutors[arr_tutors[i]]) {
                activeTutors[index] = arr_tutors[i];
                index++;
            }
        }
    }
}
