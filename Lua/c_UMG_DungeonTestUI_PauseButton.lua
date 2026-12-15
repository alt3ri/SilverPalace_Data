local c_UMG_DungeonTestUI_PauseButton = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicListControllerBase)

function c_UMG_DungeonTestUI_PauseButton:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_DungeonTestUI_PauseButton:OnEntryWidgetInitialized(index, widget)
  local parent_controller = self:GetParentController()
  if nil == parent_controller then
    _SP.Logger.LogWarn("c_UMG_DungeonTestUI_PauseButton:OnEntryWidgetInitialized: Parent controller not found (index = %s)", tostring(index))
    return
  end
  self._action = parent_controller:GetAction(index + 1)
  self:SetWidgetLuaBindingValue("Txt_Title_Text", self._action)
end

function c_UMG_DungeonTestUI_PauseButton:OnShow()
end

function c_UMG_DungeonTestUI_PauseButton:OnHidden()
end

function c_UMG_DungeonTestUI_PauseButton:OnEntryWidgetReleased(index, widget)
end

function c_UMG_DungeonTestUI_PauseButton:OnUnInitialize()
end

function c_UMG_DungeonTestUI_PauseButton:BindEvent_Btn_ClickArea_OnClicked()
  if self._action == nil then
    _SP.Logger.LogError("c_UMG_DungeonTestUI_PauseButton:BindEvent_Btn_ClickArea_OnClicked: Action not found !")
    return
  end
  local parent_controller = self:GetParentController()
  if nil == parent_controller then
    _SP.Logger.LogError("c_UMG_DungeonTestUI_PauseButton:BindEvent_Btn_ClickArea_OnClicked: Parent controller not found !")
    return
  end
  parent_controller:ExecuteAction(self._action)
end

return c_UMG_DungeonTestUI_PauseButton
