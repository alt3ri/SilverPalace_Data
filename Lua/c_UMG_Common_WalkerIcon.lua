local c_UMG_Common_WalkerIcon = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/Controller/SceneWidgetControllerBase")

function c_UMG_Common_WalkerIcon:OnConstruct()
  self.WidgetSystem = nil
  self.CurrentStateType = nil
end

function c_UMG_Common_WalkerIcon:OnInitialize()
  self.WidgetSystem = self.ParentSubModule:GetSubModuleSystem("NPCFlowMarkWidgetSystem")
  self.WidgetSystem:RegisterWidgetController(self.SceneWidgetComponentID, self)
end

function c_UMG_Common_WalkerIcon:OnUnInitialize()
  if self.WidgetSystem then
    self.WidgetSystem:UnRegisterWidgetController(self.SceneWidgetComponentID)
    self.WidgetSystem = nil
  end
end

function c_UMG_Common_WalkerIcon:OnShow()
  self:UpdateVisibility(false)
end

function c_UMG_Common_WalkerIcon:SetCure(DelegateID, LoadedObject)
  _SP.UIManager:SetSceneWidgetComponentDistanceCurve(self.SceneWidgetComponentID, LoadedObject)
end

function c_UMG_Common_WalkerIcon:UpdateWalkerIcon(NPCMarkType)
  self.WidgetBP:PlayAnimation(self.WidgetBP.AN_Mark_In)
  if NPCMarkType == _SP.DataManager.DataEnumTypeConfig.NPCMarkType.Civilian then
    self.WidgetBP.IconSwitcher:SetActiveWidgetIndex(0)
  elseif NPCMarkType == _SP.DataManager.DataEnumTypeConfig.NPCMarkType.Monster then
    self.WidgetBP.IconSwitcher:SetActiveWidgetIndex(1)
  end
end

function c_UMG_Common_WalkerIcon:UpdateVisibility(Visibility)
  if Visibility then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Hidden)
  end
end

return c_UMG_Common_WalkerIcon
