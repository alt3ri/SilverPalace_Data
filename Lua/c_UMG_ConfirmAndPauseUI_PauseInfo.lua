local c_UMG_ConfirmAndPauseUI_PauseInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ConfirmAndPauseUI_PauseInfo:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_ActionName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_ConfirmAndPauseUI_PauseInfo:UpdateText()
  local TaskNavModule = self.ParentSubModule.MainModule:GetSubModule("TaskNavModule")
  if not TaskNavModule then
    return
  end
  local ActionIDList = TaskNavModule:GetCurTrackActionIDList()
  local TaskNavSystem = TaskNavModule:GetSubModuleSystem("TaskNavSystem")
  if TaskNavSystem then
    local ActionID = ActionIDList[1]
    local ActionUIConfig = TaskNavSystem:GetActionUIConfig(ActionID)
    if ActionUIConfig then
      self:SetWidgetLuaBindingLocalizedText("Text_ActionName_Text", ActionUIConfig.action_description)
    else
      self:OnHide_ControllerBase()
    end
  end
end

function c_UMG_ConfirmAndPauseUI_PauseInfo:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_ConfirmAndPauseUI_PauseInfo:OnShow()
  self:UpdateText()
end

function c_UMG_ConfirmAndPauseUI_PauseInfo:OnHidden()
end

function c_UMG_ConfirmAndPauseUI_PauseInfo:OnIconLoaded(Texture)
  if Texture then
    self.WidgetBP.Img_Task:SetBrushFromTexture(Texture)
  end
end

return c_UMG_ConfirmAndPauseUI_PauseInfo
