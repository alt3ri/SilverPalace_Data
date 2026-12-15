local c_UMG_DungeonTestUI_Victory = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DungeonTestUI_Victory:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_FightTotalTime_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self._system = self:GetSubModuleSystem("VictoryUI")
end

function c_UMG_DungeonTestUI_Victory:OnShow()
  self:SetWidgetLuaBindingValue("Txt_FightTotalTime_Text", string.format("Fight total Time: %s", self.ParentSubModule.FlowControllerModule:GetFormattedFightTotalTime()))
end

function c_UMG_DungeonTestUI_Victory:OnHidden()
end

function c_UMG_DungeonTestUI_Victory:OnUnInitialize()
end

function c_UMG_DungeonTestUI_Victory:BindEvent_Btn_Again_ButtonClickedEvent()
  self._system:OnRestart()
end

function c_UMG_DungeonTestUI_Victory:BindEvent_Btn_Switch_ButtonClickedEvent()
  self._system:OnSelectDungeon()
end

return c_UMG_DungeonTestUI_Victory
