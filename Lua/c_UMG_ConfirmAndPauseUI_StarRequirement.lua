local c_UMG_ConfirmAndPauseUI_StarRequirement = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ConfirmAndPauseUI_StarRequirement:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TaskIconSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    TaskDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vertical_StarRequirement_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Size_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarRequirement_1_Txt_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarRequirement_2_Txt_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarRequirement_3_Txt_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.TaskIconSwitcher_ActiveWidgetIndex = 0
  self.WidgetBinding.TaskDesc_Text = ""
  self.WidgetBinding.Txt_Title_Text = ""
  self.WidgetBinding.StarRequirement_1_Txt_Requirement_Text = ""
  self.WidgetBinding.StarRequirement_2_Txt_Requirement_Text = ""
  self.WidgetBinding.StarRequirement_3_Txt_Requirement_Text = ""
  self.DungeonModule = self:GetOtherSubModule("DungeonModule")
  self.DungeonUIModule = self:GetOtherSubModule("DungeonUIModule")
  self.DungeonUIDispatcherModule = self:GetOtherSubModule("DungeonUIDispatcher")
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  local WidgetBindingNameList = {
    "Vertical_StarRequirement_Visibility",
    "Size_Title_Visibility",
    "Txt_Title_Text",
    "StarRequirement_1_Txt_Requirement_Text",
    "StarRequirement_2_Txt_Requirement_Text",
    "StarRequirement_3_Txt_Requirement_Text"
  }
  self:InitTraceInfoController()
  if self.DungeonUIModule then
    local DungeonTask_Lua = self.DungeonUIModule:GetViewModel():GetWidgetLuaObject("UMG_Dungeon_Task")
    if DungeonTask_Lua then
      for _, WidgetBindingName in pairs(WidgetBindingNameList) do
        self:SetWidgetLuaBindingValue(WidgetBindingName, DungeonTask_Lua.WidgetBinding[WidgetBindingName])
      end
      if self.TraceInfoController then
        if DungeonTask_Lua.CurIconName then
          self.TraceInfoController:SetIconName(DungeonTask_Lua.CurIconName)
        end
        if DungeonTask_Lua.CurTraceInfoArgs then
          self.TraceInfoController:SetTextByTransID(table.unpack(DungeonTask_Lua.CurTraceInfoArgs))
        end
      end
    end
  end
end

function c_UMG_ConfirmAndPauseUI_StarRequirement:OnUnInitialize()
  self:UnInitTraceInfoController()
end

function c_UMG_ConfirmAndPauseUI_StarRequirement:OnShow()
  if self.DungeonModule and self.DungeonModule:IsAbyssType() then
    self:InitAbyssInfo()
  end
end

function c_UMG_ConfirmAndPauseUI_StarRequirement:OnHidden()
end

function c_UMG_ConfirmAndPauseUI_StarRequirement:InitAbyssInfo()
  local TargetInfoList = self.DungeonUIDispatcherModule:GetCurAbyssTargetInfoList()
  for index, TargetInfo in pairs(TargetInfoList) do
    self:SetWidgetLuaBindingLocalizedText("StarRequirement_" .. index .. "_Txt_Requirement_Text", TargetInfo.Desc)
    local Widget = self.WidgetBP["StarRequirement_" .. tostring(index)]
    if Widget then
      if TargetInfo.bFailed then
        Widget:SetRenderOpacity(0.5)
        Widget.Star_State:WBPSetLight(false)
      else
        Widget:SetRenderOpacity(1)
        Widget.Star_State:WBPSetLight(true)
      end
    end
  end
end

function c_UMG_ConfirmAndPauseUI_StarRequirement:InitTraceInfoController()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    self.TraceInfoController = PlatformUIModule:GetWidgetController("UMG_HUDCommon_TraceInfo_New", self.WidgetBP.TraceInfo_New)
  end
end

function c_UMG_ConfirmAndPauseUI_StarRequirement:UnInitTraceInfoController()
  if self.TraceInfoController then
    self.TraceInfoController:Release()
    self.TraceInfoController = nil
  end
end

return c_UMG_ConfirmAndPauseUI_StarRequirement
