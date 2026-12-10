IF OBJECT_ID(N'[__EFMigrationsHistory]') IS NULL
BEGIN
    CREATE TABLE [__EFMigrationsHistory] (
        [MigrationId] nvarchar(150) NOT NULL,
        [ProductVersion] nvarchar(32) NOT NULL,
        CONSTRAINT [PK___EFMigrationsHistory] PRIMARY KEY ([MigrationId])
    );
END;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE TABLE [AcademicTerms] (
        [TermId] int NOT NULL IDENTITY,
        [TermName] nvarchar(100) NOT NULL,
        [RegistrationStartDate] datetime2 NOT NULL,
        [RegistrationEndDate] datetime2 NOT NULL,
        [WithdrawalDeadline] datetime2 NOT NULL,
        [IsActive] bit NOT NULL,
        CONSTRAINT [PK_AcademicTerms] PRIMARY KEY ([TermId]),
        CONSTRAINT [CK_TermDates] CHECK ([RegistrationEndDate] > [RegistrationStartDate])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE TABLE [AspNetRoles] (
        [Id] nvarchar(450) NOT NULL,
        [Name] nvarchar(256) NULL,
        [NormalizedName] nvarchar(256) NULL,
        [ConcurrencyStamp] nvarchar(max) NULL,
        CONSTRAINT [PK_AspNetRoles] PRIMARY KEY ([Id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE TABLE [AspNetUsers] (
        [Id] nvarchar(450) NOT NULL,
        [FullName] nvarchar(150) NOT NULL,
        [StudentRollNumber] nvarchar(50) NULL,
        [IsActive] bit NOT NULL,
        [CreatedAt] datetime2 NOT NULL,
        [UserName] nvarchar(256) NULL,
        [NormalizedUserName] nvarchar(256) NULL,
        [Email] nvarchar(256) NULL,
        [NormalizedEmail] nvarchar(256) NULL,
        [EmailConfirmed] bit NOT NULL,
        [PasswordHash] nvarchar(max) NULL,
        [SecurityStamp] nvarchar(max) NULL,
        [ConcurrencyStamp] nvarchar(max) NULL,
        [PhoneNumber] nvarchar(max) NULL,
        [PhoneNumberConfirmed] bit NOT NULL,
        [TwoFactorEnabled] bit NOT NULL,
        [LockoutEnd] datetimeoffset NULL,
        [LockoutEnabled] bit NOT NULL,
        [AccessFailedCount] int NOT NULL,
        CONSTRAINT [PK_AspNetUsers] PRIMARY KEY ([Id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE TABLE [Courses] (
        [CourseId] int NOT NULL IDENTITY,
        [CourseCode] nvarchar(20) NOT NULL,
        [CourseTitle] nvarchar(200) NOT NULL,
        [Description] nvarchar(1000) NULL,
        [Credits] int NOT NULL,
        [IsActive] bit NOT NULL,
        CONSTRAINT [PK_Courses] PRIMARY KEY ([CourseId]),
        CONSTRAINT [CK_Courses_Credits] CHECK ([Credits] > 0)
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE TABLE [AspNetRoleClaims] (
        [Id] int NOT NULL IDENTITY,
        [RoleId] nvarchar(450) NOT NULL,
        [ClaimType] nvarchar(max) NULL,
        [ClaimValue] nvarchar(max) NULL,
        CONSTRAINT [PK_AspNetRoleClaims] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_AspNetRoleClaims_AspNetRoles_RoleId] FOREIGN KEY ([RoleId]) REFERENCES [AspNetRoles] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE TABLE [AspNetUserClaims] (
        [Id] int NOT NULL IDENTITY,
        [UserId] nvarchar(450) NOT NULL,
        [ClaimType] nvarchar(max) NULL,
        [ClaimValue] nvarchar(max) NULL,
        CONSTRAINT [PK_AspNetUserClaims] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_AspNetUserClaims_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE TABLE [AspNetUserLogins] (
        [LoginProvider] nvarchar(450) NOT NULL,
        [ProviderKey] nvarchar(450) NOT NULL,
        [ProviderDisplayName] nvarchar(max) NULL,
        [UserId] nvarchar(450) NOT NULL,
        CONSTRAINT [PK_AspNetUserLogins] PRIMARY KEY ([LoginProvider], [ProviderKey]),
        CONSTRAINT [FK_AspNetUserLogins_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE TABLE [AspNetUserRoles] (
        [UserId] nvarchar(450) NOT NULL,
        [RoleId] nvarchar(450) NOT NULL,
        CONSTRAINT [PK_AspNetUserRoles] PRIMARY KEY ([UserId], [RoleId]),
        CONSTRAINT [FK_AspNetUserRoles_AspNetRoles_RoleId] FOREIGN KEY ([RoleId]) REFERENCES [AspNetRoles] ([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_AspNetUserRoles_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE TABLE [AspNetUserTokens] (
        [UserId] nvarchar(450) NOT NULL,
        [LoginProvider] nvarchar(450) NOT NULL,
        [Name] nvarchar(450) NOT NULL,
        [Value] nvarchar(max) NULL,
        CONSTRAINT [PK_AspNetUserTokens] PRIMARY KEY ([UserId], [LoginProvider], [Name]),
        CONSTRAINT [FK_AspNetUserTokens_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE TABLE [CourseBatches] (
        [BatchId] int NOT NULL IDENTITY,
        [CourseId] int NOT NULL,
        [TermId] int NOT NULL,
        [BatchCode] nvarchar(50) NOT NULL,
        [InstructorName] nvarchar(150) NOT NULL,
        [MaxCapacity] int NOT NULL,
        [EnrolledCount] int NOT NULL,
        [RequiresManualApproval] bit NOT NULL,
        [RowVersion] rowversion NOT NULL,
        CONSTRAINT [PK_CourseBatches] PRIMARY KEY ([BatchId]),
        CONSTRAINT [CK_Batch_EnrolledCount] CHECK ([EnrolledCount] >= 0),
        CONSTRAINT [CK_Batch_MaxCapacity] CHECK ([MaxCapacity] > 0),
        CONSTRAINT [CK_CapacityLimit] CHECK ([EnrolledCount] <= [MaxCapacity]),
        CONSTRAINT [FK_CourseBatches_AcademicTerms_TermId] FOREIGN KEY ([TermId]) REFERENCES [AcademicTerms] ([TermId]),
        CONSTRAINT [FK_CourseBatches_Courses_CourseId] FOREIGN KEY ([CourseId]) REFERENCES [Courses] ([CourseId])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE TABLE [CoursePrerequisites] (
        [CourseId] int NOT NULL,
        [RequiredCourseId] int NOT NULL,
        CONSTRAINT [PK_CoursePrerequisites] PRIMARY KEY ([CourseId], [RequiredCourseId]),
        CONSTRAINT [CK_NoSelfPrerequisite] CHECK ([CourseId] <> [RequiredCourseId]),
        CONSTRAINT [FK_CoursePrerequisites_Courses_CourseId] FOREIGN KEY ([CourseId]) REFERENCES [Courses] ([CourseId]),
        CONSTRAINT [FK_CoursePrerequisites_Courses_RequiredCourseId] FOREIGN KEY ([RequiredCourseId]) REFERENCES [Courses] ([CourseId])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE TABLE [StudentCompletedCourses] (
        [CompletionId] int NOT NULL IDENTITY,
        [StudentId] nvarchar(450) NOT NULL,
        [CourseId] int NOT NULL,
        [Grade] nvarchar(5) NOT NULL,
        [CompletedDate] date NOT NULL,
        CONSTRAINT [PK_StudentCompletedCourses] PRIMARY KEY ([CompletionId]),
        CONSTRAINT [FK_StudentCompletedCourses_AspNetUsers_StudentId] FOREIGN KEY ([StudentId]) REFERENCES [AspNetUsers] ([Id]),
        CONSTRAINT [FK_StudentCompletedCourses_Courses_CourseId] FOREIGN KEY ([CourseId]) REFERENCES [Courses] ([CourseId])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE TABLE [BatchSchedules] (
        [ScheduleId] int NOT NULL IDENTITY,
        [BatchId] int NOT NULL,
        [DayOfWeek] int NOT NULL,
        [StartTime] time NOT NULL,
        [EndTime] time NOT NULL,
        [RoomNumber] nvarchar(50) NULL,
        CONSTRAINT [PK_BatchSchedules] PRIMARY KEY ([ScheduleId]),
        CONSTRAINT [CK_Schedule_DayOfWeek] CHECK ([DayOfWeek] BETWEEN 0 AND 6),
        CONSTRAINT [CK_ValidTimeSlot] CHECK ([EndTime] > [StartTime]),
        CONSTRAINT [FK_BatchSchedules_CourseBatches_BatchId] FOREIGN KEY ([BatchId]) REFERENCES [CourseBatches] ([BatchId]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE TABLE [EnrollmentRequests] (
        [EnrollmentId] int NOT NULL IDENTITY,
        [SubmissionIdentifier] uniqueidentifier NOT NULL,
        [StudentId] nvarchar(450) NOT NULL,
        [BatchId] int NOT NULL,
        [Status] nvarchar(30) NOT NULL,
        [DecisionReason] nvarchar(500) NULL,
        [JsonBlobUrl] nvarchar(500) NULL,
        [EvidenceBlobUrl] nvarchar(500) NULL,
        [SubmittedAt] datetime2 NULL,
        [ProcessedAt] datetime2 NULL,
        [ReviewedByAdminId] nvarchar(450) NULL,
        CONSTRAINT [PK_EnrollmentRequests] PRIMARY KEY ([EnrollmentId]),
        CONSTRAINT [FK_EnrollmentRequests_AspNetUsers_ReviewedByAdminId] FOREIGN KEY ([ReviewedByAdminId]) REFERENCES [AspNetUsers] ([Id]),
        CONSTRAINT [FK_EnrollmentRequests_AspNetUsers_StudentId] FOREIGN KEY ([StudentId]) REFERENCES [AspNetUsers] ([Id]),
        CONSTRAINT [FK_EnrollmentRequests_CourseBatches_BatchId] FOREIGN KEY ([BatchId]) REFERENCES [CourseBatches] ([BatchId])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE TABLE [EnrollmentHistoryLogs] (
        [HistoryId] int NOT NULL IDENTITY,
        [EnrollmentId] int NOT NULL,
        [PreviousStatus] nvarchar(30) NULL,
        [NewStatus] nvarchar(30) NOT NULL,
        [ChangedByUserId] nvarchar(450) NULL,
        [Remarks] nvarchar(500) NULL,
        [ChangedAt] datetime2 NOT NULL,
        CONSTRAINT [PK_EnrollmentHistoryLogs] PRIMARY KEY ([HistoryId]),
        CONSTRAINT [FK_EnrollmentHistoryLogs_AspNetUsers_ChangedByUserId] FOREIGN KEY ([ChangedByUserId]) REFERENCES [AspNetUsers] ([Id]),
        CONSTRAINT [FK_EnrollmentHistoryLogs_EnrollmentRequests_EnrollmentId] FOREIGN KEY ([EnrollmentId]) REFERENCES [EnrollmentRequests] ([EnrollmentId]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE TABLE [NotificationLogs] (
        [NotificationId] int NOT NULL IDENTITY,
        [EnrollmentId] int NOT NULL,
        [RecipientEmail] nvarchar(256) NOT NULL,
        [Subject] nvarchar(250) NOT NULL,
        [DeliveryStatus] nvarchar(50) NOT NULL,
        [SentAt] datetime2 NOT NULL,
        CONSTRAINT [PK_NotificationLogs] PRIMARY KEY ([NotificationId]),
        CONSTRAINT [FK_NotificationLogs_EnrollmentRequests_EnrollmentId] FOREIGN KEY ([EnrollmentId]) REFERENCES [EnrollmentRequests] ([EnrollmentId]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE UNIQUE INDEX [IX_AcademicTerms_TermName] ON [AcademicTerms] ([TermName]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_AspNetRoleClaims_RoleId] ON [AspNetRoleClaims] ([RoleId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [RoleNameIndex] ON [AspNetRoles] ([NormalizedName]) WHERE [NormalizedName] IS NOT NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_AspNetUserClaims_UserId] ON [AspNetUserClaims] ([UserId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_AspNetUserLogins_UserId] ON [AspNetUserLogins] ([UserId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_AspNetUserRoles_RoleId] ON [AspNetUserRoles] ([RoleId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE INDEX [EmailIndex] ON [AspNetUsers] ([NormalizedEmail]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [IX_AspNetUsers_StudentRollNumber] ON [AspNetUsers] ([StudentRollNumber]) WHERE [StudentRollNumber] IS NOT NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [UserNameIndex] ON [AspNetUsers] ([NormalizedUserName]) WHERE [NormalizedUserName] IS NOT NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_BatchSchedules_BatchId] ON [BatchSchedules] ([BatchId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_CourseBatches_CourseId] ON [CourseBatches] ([CourseId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE UNIQUE INDEX [UQ_Term_BatchCode] ON [CourseBatches] ([TermId], [BatchCode]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_CoursePrerequisites_RequiredCourseId] ON [CoursePrerequisites] ([RequiredCourseId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE UNIQUE INDEX [IX_Courses_CourseCode] ON [Courses] ([CourseCode]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_EnrollmentHistoryLogs_ChangedByUserId] ON [EnrollmentHistoryLogs] ([ChangedByUserId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_EnrollmentHistoryLogs_EnrollmentId] ON [EnrollmentHistoryLogs] ([EnrollmentId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_EnrollmentRequests_BatchId] ON [EnrollmentRequests] ([BatchId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_EnrollmentRequests_ReviewedByAdminId] ON [EnrollmentRequests] ([ReviewedByAdminId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE UNIQUE INDEX [IX_EnrollmentRequests_SubmissionIdentifier] ON [EnrollmentRequests] ([SubmissionIdentifier]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [UX_ActiveStudentBatchEnrollment] ON [EnrollmentRequests] ([StudentId], [BatchId]) WHERE [Status] IN (''Submitted'', ''PendingReview'', ''Confirmed'')');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_NotificationLogs_EnrollmentId] ON [NotificationLogs] ([EnrollmentId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_StudentCompletedCourses_CourseId] ON [StudentCompletedCourses] ([CourseId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    CREATE UNIQUE INDEX [UQ_Student_CompletedCourse] ON [StudentCompletedCourses] ([StudentId], [CourseId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207190752_InitialCreate'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261207190752_InitialCreate', N'9.0.0');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209104500_UpdateBatchUniquenessAndIdConstraints'
)
BEGIN
    DROP INDEX [IX_CourseBatches_CourseId] ON [CourseBatches];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209104500_UpdateBatchUniquenessAndIdConstraints'
)
BEGIN
    DROP INDEX [UQ_Term_BatchCode] ON [CourseBatches];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209104500_UpdateBatchUniquenessAndIdConstraints'
)
BEGIN
    CREATE INDEX [IX_CourseBatches_TermId] ON [CourseBatches] ([TermId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209104500_UpdateBatchUniquenessAndIdConstraints'
)
BEGIN
    CREATE UNIQUE INDEX [UQ_Course_Term_BatchCode] ON [CourseBatches] ([CourseId], [TermId], [BatchCode]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209104500_UpdateBatchUniquenessAndIdConstraints'
)
BEGIN
    EXEC(N'ALTER TABLE [CourseBatches] ADD CONSTRAINT [CK_CourseBatches_BatchCode_NotEmpty] CHECK ([BatchCode] <> '''')');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209104500_UpdateBatchUniquenessAndIdConstraints'
)
BEGIN
    EXEC(N'ALTER TABLE [Courses] ADD CONSTRAINT [CK_Courses_CourseCode_NotEmpty] CHECK ([CourseCode] <> '''')');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209104500_UpdateBatchUniquenessAndIdConstraints'
)
BEGIN
    EXEC(N'ALTER TABLE [AspNetUsers] ADD CONSTRAINT [CK_AspNetUsers_StudentRollNumber_NotEmpty] CHECK ([StudentRollNumber] IS NULL OR [StudentRollNumber] <> '''')');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209104500_UpdateBatchUniquenessAndIdConstraints'
)
BEGIN
    EXEC(N'ALTER TABLE [AcademicTerms] ADD CONSTRAINT [CK_AcademicTerms_TermName_NotEmpty] CHECK ([TermName] <> '''')');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209104500_UpdateBatchUniquenessAndIdConstraints'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261209104500_UpdateBatchUniquenessAndIdConstraints', N'9.0.0');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209113000_AddAcademicTermEnrollmentStatus'
)
BEGIN
    ALTER TABLE [AcademicTerms] ADD [EnrollmentStatus] nvarchar(20) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209113000_AddAcademicTermEnrollmentStatus'
)
BEGIN
    EXEC(N'ALTER TABLE [AcademicTerms] ADD CONSTRAINT [CK_AcademicTerms_EnrollmentStatus] CHECK ([EnrollmentStatus] IS NULL OR [EnrollmentStatus] IN (''Upcoming'', ''Open'', ''Closed''))');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209113000_AddAcademicTermEnrollmentStatus'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261209113000_AddAcademicTermEnrollmentStatus', N'9.0.0');
END;

COMMIT;
GO

