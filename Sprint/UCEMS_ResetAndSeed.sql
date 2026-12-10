/* ============================================================================
   UCEMS — Full Data Reset & Comprehensive Test Seed Script (SQL Server / T-SQL)
   ----------------------------------------------------------------------------
   - Preserves ALL database structure (tables, keys, indexes, constraints).
   - Removes all trash/test data cleanly in FK-safe order & resets IDENTITY seeds.
   - Preserves AspNetRoles and your existing admin@university.edu account
     (or creates admin@university.edu with password 'Admin@123' if missing).
   - Seeds 4-8 realistic records per module covering every workflow & edge case:
       * 5 Student Accounts (4 Active + 1 Inactive) — Password: Student@123
       * 4 Academic Terms (Closed, Open, Upcoming, Inactive)
       * 7 Master Courses + 4 Prerequisite chains (single & multi-prerequisite)
       * 8 Course Batches + Schedules (Open, 1-seat-left, Full, Manual Review,
         Time-Conflict overlap, Past Term, Upcoming Term)
       * 6 Student Completed Courses (for prerequisite pass/fail testing)
       * 12 Enrollment Requests covering ALL 6 statuses:
         Draft, Submitted, PendingReview, Confirmed, Rejected, Withdrawn
       * Enrollment History Logs & Notification Logs
   ============================================================================ */

-- Uncomment and adjust database name if needed:
-- USE [UCEMS_DevDb];
-- GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

BEGIN TRY

    /* ========================================================================
       STEP 1: CLEAN ALL EXISTING DATA (FK-SAFE ORDER, STRUCTURE PRESERVED)
       ======================================================================== */
    DELETE FROM dbo.NotificationLogs;
    DELETE FROM dbo.EnrollmentHistoryLogs;
    DELETE FROM dbo.EnrollmentRequests;
    DELETE FROM dbo.StudentCompletedCourses;
    DELETE FROM dbo.BatchSchedules;
    DELETE FROM dbo.CourseBatches;
    DELETE FROM dbo.CoursePrerequisites;
    DELETE FROM dbo.Courses;
    DELETE FROM dbo.AcademicTerms;

    -- Remove all non-admin users (keeps admin@university.edu and AspNetRoles intact)
    DELETE ur
    FROM dbo.AspNetUserRoles ur
    INNER JOIN dbo.AspNetUsers u ON u.Id = ur.UserId
    WHERE u.NormalizedEmail <> 'ADMIN@UNIVERSITY.EDU' OR u.NormalizedEmail IS NULL;

    DELETE uc
    FROM dbo.AspNetUserClaims uc
    INNER JOIN dbo.AspNetUsers u ON u.Id = uc.UserId
    WHERE u.NormalizedEmail <> 'ADMIN@UNIVERSITY.EDU' OR u.NormalizedEmail IS NULL;

    DELETE ul
    FROM dbo.AspNetUserLogins ul
    INNER JOIN dbo.AspNetUsers u ON u.Id = ul.UserId
    WHERE u.NormalizedEmail <> 'ADMIN@UNIVERSITY.EDU' OR u.NormalizedEmail IS NULL;

    DELETE ut
    FROM dbo.AspNetUserTokens ut
    INNER JOIN dbo.AspNetUsers u ON u.Id = ut.UserId
    WHERE u.NormalizedEmail <> 'ADMIN@UNIVERSITY.EDU' OR u.NormalizedEmail IS NULL;

    DELETE FROM dbo.AspNetUsers
    WHERE NormalizedEmail <> 'ADMIN@UNIVERSITY.EDU' OR NormalizedEmail IS NULL;

    -- Reset IDENTITY seeds so IDs start cleanly at 1
    DBCC CHECKIDENT ('dbo.NotificationLogs',      RESEED, 0) WITH NO_INFOMSGS;
    DBCC CHECKIDENT ('dbo.EnrollmentHistoryLogs', RESEED, 0) WITH NO_INFOMSGS;
    DBCC CHECKIDENT ('dbo.EnrollmentRequests',    RESEED, 0) WITH NO_INFOMSGS;
    DBCC CHECKIDENT ('dbo.StudentCompletedCourses', RESEED, 0) WITH NO_INFOMSGS;
    DBCC CHECKIDENT ('dbo.BatchSchedules',        RESEED, 0) WITH NO_INFOMSGS;
    DBCC CHECKIDENT ('dbo.CourseBatches',         RESEED, 0) WITH NO_INFOMSGS;
    DBCC CHECKIDENT ('dbo.Courses',               RESEED, 0) WITH NO_INFOMSGS;
    DBCC CHECKIDENT ('dbo.AcademicTerms',         RESEED, 0) WITH NO_INFOMSGS;

    /* ========================================================================
       STEP 2: ENSURE ROLES & ADMIN ACCOUNT EXIST
       ======================================================================== */
    DECLARE @AdminRoleId   NVARCHAR(450) = (SELECT Id FROM dbo.AspNetRoles WHERE NormalizedName = 'ACADEMICADMIN');
    DECLARE @StudentRoleId NVARCHAR(450) = (SELECT Id FROM dbo.AspNetRoles WHERE NormalizedName = 'STUDENT');

    IF @AdminRoleId IS NULL
    BEGIN
        SET @AdminRoleId = CONVERT(NVARCHAR(450), NEWID());
        INSERT INTO dbo.AspNetRoles (Id, Name, NormalizedName, ConcurrencyStamp)
        VALUES (@AdminRoleId, N'AcademicAdmin', N'ACADEMICADMIN', CONVERT(NVARCHAR(MAX), NEWID()));
    END

    IF @StudentRoleId IS NULL
    BEGIN
        SET @StudentRoleId = CONVERT(NVARCHAR(450), NEWID());
        INSERT INTO dbo.AspNetRoles (Id, Name, NormalizedName, ConcurrencyStamp)
        VALUES (@StudentRoleId, N'Student', N'STUDENT', CONVERT(NVARCHAR(MAX), NEWID()));
    END

    DECLARE @AdminUserId NVARCHAR(450) = (SELECT Id FROM dbo.AspNetUsers WHERE NormalizedEmail = 'ADMIN@UNIVERSITY.EDU');
    IF @AdminUserId IS NULL
    BEGIN
        SET @AdminUserId = CONVERT(NVARCHAR(450), NEWID());
        -- Default password if newly created: Admin@123
        INSERT INTO dbo.AspNetUsers
        (
            Id, UserName, NormalizedUserName, Email, NormalizedEmail,
            EmailConfirmed, PasswordHash, SecurityStamp, ConcurrencyStamp,
            PhoneNumber, PhoneNumberConfirmed, TwoFactorEnabled,
            LockoutEnd, LockoutEnabled, AccessFailedCount,
            FullName, StudentRollNumber, IsActive, CreatedAt
        )
        VALUES
        (
            @AdminUserId,
            N'admin@university.edu', N'ADMIN@UNIVERSITY.EDU',
            N'admin@university.edu', N'ADMIN@UNIVERSITY.EDU',
            1,
            N'AQAAAAEAAYagAAAAEEoHoXLwc4zEwCWgodVJ1hs1kR763qB2iz9m3Fzez+HUq0gYHIsRCyBd7/ST7eo7Tw==',
            CONVERT(NVARCHAR(MAX), NEWID()), CONVERT(NVARCHAR(MAX), NEWID()),
            NULL, 0, 0, NULL, 1, 0,
            N'System Academic Admin', NULL, 1, GETUTCDATE()
        );
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.AspNetUserRoles WHERE UserId = @AdminUserId AND RoleId = @AdminRoleId)
    BEGIN
        INSERT INTO dbo.AspNetUserRoles (UserId, RoleId)
        VALUES (@AdminUserId, @AdminRoleId);
    END

    /* ========================================================================
       STEP 3: SEED 5 STUDENT ACCOUNTS (Password for all: Student@123)
       ======================================================================== */
    DECLARE @StudentPwdHash NVARCHAR(MAX) = N'AQAAAAEAAYagAAAAEES7X+G1bJYOsJ8BRMLpQ+tBTYEHAhCJu23kZj72vX0t7E9pA376hGXeBvTIWMxZcg==';
    DECLARE @Now DATETIME2 = GETUTCDATE();

    DECLARE @Stu1Id NVARCHAR(450) = CONVERT(NVARCHAR(450), NEWID()); -- Aarav Sharma   (STU-2026-0001) - Active, prereqs CS-101 + MATH-201
    DECLARE @Stu2Id NVARCHAR(450) = CONVERT(NVARCHAR(450), NEWID()); -- Priya Patel    (STU-2026-0002) - Active, prereqs CS-101 + MECH-101
    DECLARE @Stu3Id NVARCHAR(450) = CONVERT(NVARCHAR(450), NEWID()); -- Rohan Desai    (STU-2026-0003) - Active, NO prereqs (freshman)
    DECLARE @Stu4Id NVARCHAR(450) = CONVERT(NVARCHAR(450), NEWID()); -- Ananya Nair    (STU-2026-0004) - Active, prereqs CS-101 + EE-101
    DECLARE @Stu5Id NVARCHAR(450) = CONVERT(NVARCHAR(450), NEWID()); -- Kabir Mehta    (STU-2026-0005) - Inactive (tests reactivate/status)

    INSERT INTO dbo.AspNetUsers
    (
        Id, UserName, NormalizedUserName, Email, NormalizedEmail,
        EmailConfirmed, PasswordHash, SecurityStamp, ConcurrencyStamp,
        PhoneNumber, PhoneNumberConfirmed, TwoFactorEnabled,
        LockoutEnd, LockoutEnabled, AccessFailedCount,
        FullName, StudentRollNumber, IsActive, CreatedAt
    )
    VALUES
    (@Stu1Id, N'aarav.sharma@university.edu', N'AARAV.SHARMA@UNIVERSITY.EDU', N'aarav.sharma@university.edu', N'AARAV.SHARMA@UNIVERSITY.EDU', 1, @StudentPwdHash, CONVERT(NVARCHAR(MAX), NEWID()), CONVERT(NVARCHAR(MAX), NEWID()), NULL, 0, 0, NULL, 1, 0, N'Aarav Sharma', N'STU-2026-0001', 1, DATEADD(DAY, -60, @Now)),
    (@Stu2Id, N'priya.patel@university.edu',  N'PRIYA.PATEL@UNIVERSITY.EDU',  N'priya.patel@university.edu',  N'PRIYA.PATEL@UNIVERSITY.EDU',  1, @StudentPwdHash, CONVERT(NVARCHAR(MAX), NEWID()), CONVERT(NVARCHAR(MAX), NEWID()), NULL, 0, 0, NULL, 1, 0, N'Priya Patel',  N'STU-2026-0002', 1, DATEADD(DAY, -55, @Now)),
    (@Stu3Id, N'rohan.desai@university.edu',  N'ROHAN.DESAI@UNIVERSITY.EDU',  N'rohan.desai@university.edu',  N'ROHAN.DESAI@UNIVERSITY.EDU',  1, @StudentPwdHash, CONVERT(NVARCHAR(MAX), NEWID()), CONVERT(NVARCHAR(MAX), NEWID()), NULL, 0, 0, NULL, 1, 0, N'Rohan Desai',  N'STU-2026-0003', 1, DATEADD(DAY, -30, @Now)),
    (@Stu4Id, N'ananya.nair@university.edu',  N'ANANYA.NAIR@UNIVERSITY.EDU',  N'ananya.nair@university.edu',  N'ANANYA.NAIR@UNIVERSITY.EDU',  1, @StudentPwdHash, CONVERT(NVARCHAR(MAX), NEWID()), CONVERT(NVARCHAR(MAX), NEWID()), NULL, 0, 0, NULL, 1, 0, N'Ananya Nair',  N'STU-2026-0004', 1, DATEADD(DAY, -45, @Now)),
    (@Stu5Id, N'kabir.mehta@university.edu',  N'KABIR.MEHTA@UNIVERSITY.EDU',  N'kabir.mehta@university.edu',  N'KABIR.MEHTA@UNIVERSITY.EDU',  1, @StudentPwdHash, CONVERT(NVARCHAR(MAX), NEWID()), CONVERT(NVARCHAR(MAX), NEWID()), NULL, 0, 0, NULL, 1, 0, N'Kabir Mehta',  N'STU-2026-0005', 0, DATEADD(DAY, -90, @Now));

    INSERT INTO dbo.AspNetUserRoles (UserId, RoleId)
    VALUES
        (@Stu1Id, @StudentRoleId),
        (@Stu2Id, @StudentRoleId),
        (@Stu3Id, @StudentRoleId),
        (@Stu4Id, @StudentRoleId),
        (@Stu5Id, @StudentRoleId);

    /* ========================================================================
       STEP 4: SEED 4 ACADEMIC TERMS (Closed, Open, Upcoming, Inactive)
       ======================================================================== */
    INSERT INTO dbo.AcademicTerms (TermName, RegistrationStartDate, RegistrationEndDate, WithdrawalDeadline, IsActive, EnrollmentStatus)
    VALUES
        (N'Fall 2025',   DATEADD(DAY, -120, @Now), DATEADD(DAY, -70, @Now),  DATEADD(DAY, -50, @Now),  1, N'Closed'),
        (N'Spring 2026', DATEADD(DAY, -10,  @Now), DATEADD(DAY,  30, @Now),  DATEADD(DAY,  45, @Now),  1, N'Open'),
        (N'Summer 2026', DATEADD(DAY,  45,  @Now), DATEADD(DAY,  90, @Now),  DATEADD(DAY, 105, @Now),  1, N'Upcoming'),
        (N'Winter 2025', DATEADD(DAY, -210, @Now), DATEADD(DAY, -160, @Now), DATEADD(DAY, -140, @Now), 0, N'Closed');

    DECLARE @TermFall25   INT = (SELECT TermId FROM dbo.AcademicTerms WHERE TermName = N'Fall 2025');
    DECLARE @TermSpring26 INT = (SELECT TermId FROM dbo.AcademicTerms WHERE TermName = N'Spring 2026');
    DECLARE @TermSummer26 INT = (SELECT TermId FROM dbo.AcademicTerms WHERE TermName = N'Summer 2026');

    /* ========================================================================
       STEP 5: SEED 7 MASTER COURSES + 4 PREREQUISITE CHAINS
       ======================================================================== */
    INSERT INTO dbo.Courses (CourseCode, CourseTitle, Description, Credits, IsActive)
    VALUES
        (N'CS-101',   N'Intro to Computer Science',             N'Foundations of programming, algorithms, and problem solving.',           3, 1),
        (N'CS-210',   N'Cloud Architecture',                    N'Design and deployment of resilient cloud-native distributed apps.',      4, 1),
        (N'CS-305',   N'Distributed Systems',                   N'Consensus, replication, fault tolerance, and scalable system design.',   4, 1),
        (N'MECH-101', N'Engineering Mechanics',                 N'Statics, dynamics, and equilibrium analysis of engineering systems.',    3, 1),
        (N'MECH-201', N'Thermodynamics',                        N'Laws of thermodynamics, entropy, and energy conversion cycles.',         4, 1),
        (N'EE-101',   N'Fundamentals of Electrical Engineering', N'Circuit theory, Kirchhoff laws, AC/DC analysis, and semiconductors.',   3, 1),
        (N'MATH-201', N'Linear Algebra & Probability',          N'Matrices, vector spaces, eigenvalues, and statistical inference.',       3, 1);

    DECLARE @CS101   INT = (SELECT CourseId FROM dbo.Courses WHERE CourseCode = N'CS-101');
    DECLARE @CS210   INT = (SELECT CourseId FROM dbo.Courses WHERE CourseCode = N'CS-210');
    DECLARE @CS305   INT = (SELECT CourseId FROM dbo.Courses WHERE CourseCode = N'CS-305');
    DECLARE @MECH101 INT = (SELECT CourseId FROM dbo.Courses WHERE CourseCode = N'MECH-101');
    DECLARE @MECH201 INT = (SELECT CourseId FROM dbo.Courses WHERE CourseCode = N'MECH-201');
    DECLARE @EE101   INT = (SELECT CourseId FROM dbo.Courses WHERE CourseCode = N'EE-101');
    DECLARE @MATH201 INT = (SELECT CourseId FROM dbo.Courses WHERE CourseCode = N'MATH-201');

    INSERT INTO dbo.CoursePrerequisites (CourseId, RequiredCourseId)
    VALUES
        (@CS210,   @CS101),    -- CS-210 requires CS-101
        (@CS305,   @CS101),    -- CS-305 requires CS-101
        (@CS305,   @MATH201),  -- CS-305 also requires MATH-201 (multi-prereq check!)
        (@MECH201, @MECH101);  -- MECH-201 requires MECH-101

    /* ========================================================================
       STEP 6: SEED 8 COURSE BATCHES & SCHEDULES
       (Covers: Open seats, 1-seat-left, Full batch, Manual Review, Time overlap,
        Past Closed term, and Upcoming term)
       ======================================================================== */
    INSERT INTO dbo.CourseBatches (CourseId, TermId, BatchCode, InstructorName, MaxCapacity, EnrolledCount, RequiresManualApproval)
    VALUES
        -- 1. Open, plenty of seats, auto-approve (Mon 09:00-10:30)
        (@CS101,   @TermSpring26, N'B-01', N'Dr. A. Rao',            30, 1, 0),
        -- 2. Open, ONLY 1 SEAT LEFT, overlaps Mon 10:00-11:30 with CS-101 B-01 (conflict test!)
        (@CS210,   @TermSpring26, N'B-01', N'Dr. S. Kumar',           2, 1, 0),
        -- 3. Open term, 100% FULL batch (2/2) — tests Full badge & Capacity Reports alert
        (@CS210,   @TermSpring26, N'B-02', N'Prof. Meera Nair',       2, 2, 0),
        -- 4. Open, Requires Manual Admin Review + multi-prereq (CS-101 & MATH-201)
        (@CS305,   @TermSpring26, N'B-01', N'Dr. R. Iyer',           25, 1, 1),
        -- 5. Open, Requires Manual Admin Review + prereq MECH-101
        (@MECH201, @TermSpring26, N'B-01', N'Prof. Vikram Deshmukh', 20, 0, 1),
        -- 6. Open, no prereq, auto-approve
        (@EE101,   @TermSpring26, N'B-01', N'Dr. Priya Menon',       15, 1, 0),
        -- 7. Previous Closed term (Fall 2025) — tests cross-term Enrollment Reviews & Reports
        (@CS101,   @TermFall25,   N'B-01', N'Prof. Rajesh Verma',    30, 2, 0),
        -- 8. Upcoming term (Summer 2026) — tests Upcoming enrollment window block
        (@MATH201, @TermSummer26, N'B-01', N'Dr. Kavita Sharma',     25, 0, 0);

    DECLARE @B_CS101_Spr   INT = (SELECT BatchId FROM dbo.CourseBatches WHERE CourseId = @CS101   AND TermId = @TermSpring26 AND BatchCode = N'B-01');
    DECLARE @B_CS210_B01   INT = (SELECT BatchId FROM dbo.CourseBatches WHERE CourseId = @CS210   AND TermId = @TermSpring26 AND BatchCode = N'B-01');
    DECLARE @B_CS210_B02   INT = (SELECT BatchId FROM dbo.CourseBatches WHERE CourseId = @CS210   AND TermId = @TermSpring26 AND BatchCode = N'B-02');
    DECLARE @B_CS305_Spr   INT = (SELECT BatchId FROM dbo.CourseBatches WHERE CourseId = @CS305   AND TermId = @TermSpring26 AND BatchCode = N'B-01');
    DECLARE @B_MECH201_Spr INT = (SELECT BatchId FROM dbo.CourseBatches WHERE CourseId = @MECH201 AND TermId = @TermSpring26 AND BatchCode = N'B-01');
    DECLARE @B_EE101_Spr   INT = (SELECT BatchId FROM dbo.CourseBatches WHERE CourseId = @EE101   AND TermId = @TermSpring26 AND BatchCode = N'B-01');
    DECLARE @B_CS101_Fall  INT = (SELECT BatchId FROM dbo.CourseBatches WHERE CourseId = @CS101   AND TermId = @TermFall25   AND BatchCode = N'B-01');
    DECLARE @B_MATH201_Sum INT = (SELECT BatchId FROM dbo.CourseBatches WHERE CourseId = @MATH201 AND TermId = @TermSummer26 AND BatchCode = N'B-01');

    -- DayOfWeek: 0=Sun, 1=Mon, 2=Tue, 3=Wed, 4=Thu, 5=Fri, 6=Sat
    INSERT INTO dbo.BatchSchedules (BatchId, DayOfWeek, StartTime, EndTime, RoomNumber)
    VALUES
        (@B_CS101_Spr,   1, '09:00:00', '10:30:00', N'CS-101'),
        (@B_CS210_B01,   1, '10:00:00', '11:30:00', N'CS-204'), -- Intentionally overlaps Mon 10:00-10:30 with CS-101 B-01
        (@B_CS210_B02,   3, '14:00:00', '15:30:00', N'CS-205'),
        (@B_CS305_Spr,   2, '11:00:00', '12:30:00', N'CS-301'),
        (@B_MECH201_Spr, 4, '14:00:00', '15:30:00', N'ME-102'),
        (@B_EE101_Spr,   5, '09:30:00', '11:00:00', N'EE-104'),
        (@B_CS101_Fall,  1, '09:00:00', '10:30:00', N'CS-101'),
        (@B_MATH201_Sum, 3, '10:00:00', '11:30:00', N'MH-201');

    /* ========================================================================
       STEP 7: SEED 6 STUDENT COMPLETED COURSES (Prerequisite Testing)
       ======================================================================== */
    INSERT INTO dbo.StudentCompletedCourses (StudentId, CourseId, Grade, CompletedDate)
    VALUES
        (@Stu1Id, @CS101,   N'A',  '2025-12-15'), -- Aarav: eligible for CS-210 & CS-305
        (@Stu1Id, @MATH201, N'A-', '2025-12-18'), -- Aarav: meets both CS-305 prereqs
        (@Stu2Id, @CS101,   N'B+', '2025-12-15'), -- Priya: eligible for CS-210 (missing MATH-201 for CS-305)
        (@Stu2Id, @MECH101, N'A',  '2025-12-16'), -- Priya: eligible for MECH-201
        (@Stu4Id, @CS101,   N'A+', '2025-12-15'), -- Ananya: eligible for CS-210
        (@Stu4Id, @EE101,   N'B',  '2025-12-17'); -- Ananya: already completed EE-101
        -- Rohan (@Stu3Id) intentionally has 0 completed courses (triggers prerequisite block)

    /* ========================================================================
       STEP 8: SEED 12 ENROLLMENT REQUESTS (ALL 6 STATUSES + CROSS-TERM)
       Confirmed counts match CourseBatches.EnrolledCount exactly:
         CS-101 Spr (1), CS-210 B-01 (1), CS-210 B-02 (2), CS-305 Spr (1),
         MECH-201 Spr (0), EE-101 Spr (1), CS-101 Fall (2)
       ======================================================================== */
    INSERT INTO dbo.EnrollmentRequests
    (
        SubmissionIdentifier, StudentId, BatchId, Status,
        SubmittedAt, ProcessedAt, ReviewedByAdminId, DecisionReason,
        EvidenceBlobUrl, JsonBlobUrl
    )
    VALUES
        -- 1. Confirmed — Rohan in CS-101 B-01 (Spring 2026)
        (NEWID(), @Stu3Id, @B_CS101_Spr,   N'Confirmed',     DATEADD(DAY, -7, @Now), DATEADD(DAY, -7, @Now), NULL,         N'Auto-confirmed: all eligibility checks passed.', NULL, NULL),
        -- 2. Confirmed — Aarav in CS-210 B-01 (Spring 2026, leaves 1 seat open)
        (NEWID(), @Stu1Id, @B_CS210_B01,   N'Confirmed',     DATEADD(DAY, -6, @Now), DATEADD(DAY, -6, @Now), NULL,         N'Auto-confirmed: prerequisite CS-101 verified.',  NULL, NULL),
        -- 3. Confirmed — Priya in CS-210 B-02 (Spring 2026, seat 1 of 2)
        (NEWID(), @Stu2Id, @B_CS210_B02,   N'Confirmed',     DATEADD(DAY, -6, @Now), DATEADD(DAY, -6, @Now), NULL,         N'Auto-confirmed: prerequisite CS-101 verified.',  NULL, NULL),
        -- 4. Confirmed — Ananya in CS-210 B-02 (Spring 2026, seat 2 of 2 -> FULL)
        (NEWID(), @Stu4Id, @B_CS210_B02,   N'Confirmed',     DATEADD(DAY, -5, @Now), DATEADD(DAY, -5, @Now), NULL,         N'Auto-confirmed: final seat allocated.',          NULL, NULL),
        -- 5. Confirmed (Admin Approved) — Aarav in CS-305 B-01 (Spring 2026)
        (NEWID(), @Stu1Id, @B_CS305_Spr,   N'Confirmed',     DATEADD(DAY, -5, @Now), DATEADD(DAY, -4, @Now), @AdminUserId, N'Approved by Academic Admin after review.',       NULL, NULL),
        -- 6. PendingReview — Priya in MECH-201 B-01 (Spring 2026) -> Ready to Approve/Reject in Enrollment Review!
        (NEWID(), @Stu2Id, @B_MECH201_Spr, N'PendingReview', DATEADD(DAY, -2, @Now), NULL,                   NULL,         NULL,                                              NULL, NULL),
        -- 7. PendingReview — Ananya in CS-305 B-01 (Spring 2026) -> Ready to Approve/Reject in Enrollment Review!
        (NEWID(), @Stu4Id, @B_CS305_Spr,   N'PendingReview', DATEADD(DAY, -1, @Now), NULL,                   NULL,         NULL,                                              NULL, NULL),
        -- 8. Confirmed — Rohan in EE-101 B-01 (Spring 2026)
        (NEWID(), @Stu3Id, @B_EE101_Spr,   N'Confirmed',     DATEADD(DAY, -4, @Now), DATEADD(DAY, -4, @Now), NULL,         N'Auto-confirmed: all eligibility checks passed.', NULL, NULL),
        -- 9. Draft — Priya in EE-101 B-01 (Spring 2026) -> Tests Draft submission / delete
        (NEWID(), @Stu2Id, @B_EE101_Spr,   N'Draft',         NULL,                   NULL,                   NULL,         NULL,                                              NULL, NULL),
        -- 10. Submitted — Aarav in EE-101 B-01 (Spring 2026) -> Tests Submitted/Processing state
        (NEWID(), @Stu1Id, @B_EE101_Spr,   N'Submitted',     DATEADD(HOUR, -3, @Now), NULL,                  NULL,         NULL,                                              NULL, NULL),
        -- 11. Withdrawn — Ananya in EE-101 B-01 (Spring 2026) -> Tests Withdrawn history
        (NEWID(), @Stu4Id, @B_EE101_Spr,   N'Withdrawn',     DATEADD(DAY, -8, @Now), DATEADD(DAY, -3, @Now), NULL,         N'Withdrawn by student prior to deadline.',        NULL, NULL),
        -- 12. Confirmed (Previous Term Fall 2025) — Aarav in CS-101 B-01
        (NEWID(), @Stu1Id, @B_CS101_Fall,  N'Confirmed',     DATEADD(DAY, -100, @Now), DATEADD(DAY, -100, @Now), NULL,     N'Auto-confirmed in Fall 2025.',                   NULL, NULL),
        -- 13. Confirmed (Previous Term Fall 2025) — Priya in CS-101 B-01
        (NEWID(), @Stu2Id, @B_CS101_Fall,  N'Confirmed',     DATEADD(DAY, -99, @Now),  DATEADD(DAY, -99, @Now),  NULL,     N'Auto-confirmed in Fall 2025.',                   NULL, NULL),
        -- 14. PendingReview (Previous Term Fall 2025) — Ananya in CS-101 B-01 -> Tests Previous-Term filter in Enrollment Review!
        (NEWID(), @Stu4Id, @B_CS101_Fall,  N'PendingReview', DATEADD(DAY, -85, @Now),  NULL,                     NULL,     NULL,                                              NULL, NULL),
        -- 15. Rejected (Previous Term Fall 2025) — Rohan in CS-101 B-01 -> Tests Rejected state & reason
        (NEWID(), @Stu3Id, @B_CS101_Fall,  N'Rejected',      DATEADD(DAY, -80, @Now),  DATEADD(DAY, -78, @Now),  @AdminUserId, N'Registration documentation incomplete.',     NULL, NULL);

    /* ========================================================================
       STEP 9: SEED ENROLLMENT HISTORY LOGS & NOTIFICATION LOGS
       ======================================================================== */
    INSERT INTO dbo.EnrollmentHistoryLogs (EnrollmentId, PreviousStatus, NewStatus, ChangedByUserId, ChangedAt, Remarks)
    SELECT
        er.EnrollmentId,
        CASE er.Status
            WHEN N'Draft'         THEN NULL
            WHEN N'Submitted'     THEN N'Draft'
            WHEN N'PendingReview' THEN N'Submitted'
            WHEN N'Confirmed'     THEN N'Submitted'
            WHEN N'Rejected'      THEN N'PendingReview'
            WHEN N'Withdrawn'     THEN N'Confirmed'
        END,
        er.Status,
        COALESCE(er.ReviewedByAdminId, er.StudentId),
        COALESCE(er.ProcessedAt, er.SubmittedAt, @Now),
        COALESCE(er.DecisionReason, N'Status transitioned to ' + er.Status + N'.')
    FROM dbo.EnrollmentRequests er;

    INSERT INTO dbo.NotificationLogs (EnrollmentId, RecipientEmail, Subject, SentAt, DeliveryStatus)
    SELECT
        er.EnrollmentId,
        u.Email,
        N'UCEMS Enrollment Update: ' + c.CourseCode + N' (' + cb.BatchCode + N') - ' + er.Status,
        COALESCE(er.ProcessedAt, er.SubmittedAt, @Now),
        N'Sent'
    FROM dbo.EnrollmentRequests er
    INNER JOIN dbo.AspNetUsers   u  ON u.Id       = er.StudentId
    INNER JOIN dbo.CourseBatches cb ON cb.BatchId = er.BatchId
    INNER JOIN dbo.Courses       c  ON c.CourseId = cb.CourseId
    WHERE er.Status IN (N'Confirmed', N'Rejected', N'PendingReview', N'Withdrawn');

    COMMIT TRANSACTION;

    /* ========================================================================
       VERIFICATION SUMMARY
       ======================================================================== */
    SELECT 'AspNetUsers (All)'      AS TableName, COUNT(*) AS [RowCount] FROM dbo.AspNetUsers
    UNION ALL SELECT 'AcademicTerms',           COUNT(*) FROM dbo.AcademicTerms
    UNION ALL SELECT 'Courses',                 COUNT(*) FROM dbo.Courses
    UNION ALL SELECT 'CoursePrerequisites',     COUNT(*) FROM dbo.CoursePrerequisites
    UNION ALL SELECT 'CourseBatches',           COUNT(*) FROM dbo.CourseBatches
    UNION ALL SELECT 'BatchSchedules',          COUNT(*) FROM dbo.BatchSchedules
    UNION ALL SELECT 'StudentCompletedCourses', COUNT(*) FROM dbo.StudentCompletedCourses
    UNION ALL SELECT 'EnrollmentRequests',      COUNT(*) FROM dbo.EnrollmentRequests
    UNION ALL SELECT 'EnrollmentHistoryLogs',   COUNT(*) FROM dbo.EnrollmentHistoryLogs
    UNION ALL SELECT 'NotificationLogs',        COUNT(*) FROM dbo.NotificationLogs;

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO
