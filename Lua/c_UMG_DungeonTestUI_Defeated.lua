local c_UMG_DungeonTestUI_Defeated = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DungeonTestUI_Defeated:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_FightTotalTime_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self._system = self:GetSubModuleSystem("DefeatedUI")
end

function c_UMG_DungeonTestUI_Defeated:OnShow()
  self:SetWidgetLuaBindingValue("Txt_FightTotalTime_Text", string.format("Fight total Time: %s", self.ParentSubModule.FlowControllerModule:GetFormattedFightTotalTime()))
end

function c_UMG_DungeonTestUI_Defeated:OnHidden()
end

function c_UMG_DungeonTestUI_Defeated:OnUnInitialize()
end

function c_UMG_DungeonTestUI_Defeated:BindEvent_Btn_Again_ButtonClickedEvent()
  self._system:OnRestart()
end

function c_UMG_DungeonTestUI_Defeated:BindEvent_Btn_Switch_ButtonClickedEvent()
  self._system:OnSelectDungeon()
end

return c_UMG_DungeonTestUI_Defeated
