local c_UMG_Achievement_TaskItem_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Achievement_TaskItem_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
end

function c_UMG_Achievement_TaskItem_New:OnUnInitialize()
end

function c_UMG_Achievement_TaskItem_New:OnShow()
  _SP.Logger.Log("c_UMG_Achievement_TaskItem_New OnShow")
end

function c_UMG_Achievement_TaskItem_New:OnHidden()
end

function c_UMG_Achievement_TaskItem_New:OnInitTaskInfo(RewardID, RewardCount)
  local ItemController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Reward)
  if ItemController then
    ItemController:InitView()
    ItemController:SetItemID(RewardID, RewardCount)
  end
end

return c_UMG_Achievement_TaskItem_New
