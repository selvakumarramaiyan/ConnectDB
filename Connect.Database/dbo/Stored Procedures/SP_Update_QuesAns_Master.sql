CREATE proc [dbo].[SP_Update_QuesAns_Master] (
@Aid int,
@Description nvarchar(MAX),
@TypeId int,
@Option1 nvarchar(500),
@Option2 nvarchar(500),
@Option3 nvarchar(500),
@Option4 nvarchar(500),
@Ans1 int,
@Ans2 int,
@Ans3 int,
@Ans4 int
)
as begin 
  update TBL_Question_Ans_Master set [Description]=@Description,TypeId =@TypeId,Option1=@Option1,Option2=@Option2,Option3=@Option3,Option4=@Option4,  
        Ans1=@Ans1,Ans2=@Ans2,Ans3=@Ans3,Ans4=@Ans4 where Aid=@Aid
end