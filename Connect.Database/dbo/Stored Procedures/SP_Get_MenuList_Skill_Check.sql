CREATE PROC SP_Get_MenuList_Skill_Check  
AS BEGIN    
SELECT VId, Training, [Path], ParentId,Active FROM TBL_Skill_Check_Master WHERE Active=1 AND Active != 0 order by VId asc  
END