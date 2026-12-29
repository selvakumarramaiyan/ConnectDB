/*
    Created By    : Sathish Kumar
    Created Date  : 2026-12-28

    Procedure     : LHub.sp_DeleteTechnicalSkillsHierarchy_Dig

    Description   :
        Performs cascading soft deletion of Technical Skills
        training hierarchy records.

    Delete Logic  :
        PROCESS   - Deactivates Process, Modules,
                    Submodules and Courses.

        MODULE    - Deactivates Module, Submodules
                    and associated Courses.

        SUBMODULE - Deactivates Submodule and
                    associated Courses.

    Table Used    :
        dbo.TBL_LMS_MenuLists_Master

    Parameters    :
        @DeleteType - PROCESS, MODULE or SUBMODULE
        @VId        - Selected record identifier

    Result        :
        Success BIT
        1 - Successful
        0 - Record not found or invalid selection
*/

CREATE PROCEDURE [LHub].[sp_DeleteTechnicalSkillsHierarchy_Dig]
    @DeleteType VARCHAR(20),
    @VId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- STEP 1: Classify training hierarchy records

    ;WITH Nodes AS
    (
        SELECT
            VId,
            ProcessTraining,
            ParentId,
            GrandParentId,
            CASE
                WHEN ProcessTraining IS NULL
                     AND ParentId IS NULL
                     AND [Path] IS NULL
                THEN 'PROCESS'

                WHEN ProcessTraining IS NOT NULL
                     AND ModuleId = 0
                     AND (VFlag IS NULL OR VFlag = 0)
                     AND ([Path] IS NULL OR [Path] <> N'')
                THEN 'MODULE'

                WHEN [Path] IS NULL
                     AND OrderId = 0
                     AND ModuleId <> 0
                THEN 'SUBMODULE'

                WHEN [Path] IS NOT NULL
                     AND VFlag = 1
                     AND OrderId <> 0
                THEN 'COURSE'

                -- Non-video course entries
                WHEN ProcessTraining IS NOT NULL
                    AND ParentId IS NOT NULL
                    AND [Path] IS NULL
                    AND VFlag = 0
                    AND OrderId = 0
                    AND ModuleId IS NULL
                    AND VideoId IS NULL
                THEN 'COURSE'
            END AS Kind

        FROM dbo.TBL_LMS_MenuLists_Master WITH (HOLDLOCK)
    ),

    -- STEP 2: Identify parent and child relationships

    Branches AS
    (
        SELECT
            n.VId,
            n.Kind,
            n.ProcessTraining,

            CASE
                WHEN n.Kind = 'MODULE'
                THEN n.VId

                WHEN n.Kind = 'SUBMODULE'
                THEN n.ParentId

                WHEN n.Kind = 'COURSE'
                     AND n.ParentId = n.ProcessTraining
                THEN NULL

                WHEN n.Kind = 'COURSE'
                     AND s.VId IS NOT NULL
                THEN COALESCE(
                    NULLIF(s.ParentId, 0),
                    NULLIF(n.GrandParentId, 0)
                )

                WHEN n.Kind = 'COURSE'
                THEN COALESCE(
                    NULLIF(n.GrandParentId, 0),
                    NULLIF(n.ParentId, 0)
                )
            END AS ModuleVId,

            s.VId AS SubmoduleVId

        FROM Nodes AS n

        LEFT JOIN Nodes AS s
            ON n.Kind = 'COURSE'
            AND s.Kind = 'SUBMODULE'
            AND s.VId = n.ParentId
    )

    -- STEP 3: Deactivate selected record and its descendants

    UPDATE target
    SET Active = 0

    FROM dbo.TBL_LMS_MenuLists_Master AS target

    INNER JOIN Branches AS b
        ON b.VId = target.VId

    INNER JOIN Nodes AS root
        ON root.VId = @VId
        AND root.Kind = @DeleteType

    WHERE @VId > 0

      AND @DeleteType IN ('PROCESS', 'MODULE', 'SUBMODULE')

      AND
      (
          target.Active <> 0
          OR
          (
              target.VId = @VId
              AND @DeleteType IN ('PROCESS', 'MODULE')
          )
      )

      AND
      (
          -- Selected record
          target.VId = @VId

          -- Process and its descendants
          OR
          (
              @DeleteType = 'PROCESS'
              AND b.ProcessTraining = @VId
              AND b.Kind IN ('MODULE', 'SUBMODULE', 'COURSE')
          )

          -- Module and its descendants
          OR
          (
              @DeleteType = 'MODULE'
              AND b.ProcessTraining = root.ProcessTraining
              AND b.ModuleVId = @VId
              AND b.Kind IN ('SUBMODULE', 'COURSE')
          )

          -- Submodule and its courses
          OR
          (
              @DeleteType = 'SUBMODULE'
              AND b.ProcessTraining = root.ProcessTraining
              AND b.SubmoduleVId = @VId
              AND b.Kind = 'COURSE'
          )
      );

    -- STEP 4: Return deletion result

    SELECT CAST(
        CASE WHEN @@ROWCOUNT > 0 THEN 1 ELSE 0 END
        AS BIT
    ) AS Success;

END;