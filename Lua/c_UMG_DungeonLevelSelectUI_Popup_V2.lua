local c_UMG_DungeonLevelSelectUI_Popup_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DungeonLevelSelectUI_Popup_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Difficultylevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UnlockText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.SysRepeatableDungeonsUI = self.ParentSubModule:GetSubModuleSystem("DungeonLevelSelectUI")
  self.LvNum = 0
end

function c_UMG_DungeonLevelSelectUI_Popup_V2:OnCoreTick(DeltaTime)
  if self.AnimInTimer then
    self.AnimInTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_DungeonLevelSelectUI_Popup_V2:OnUnInitialize()
end

function c_UMG_DungeonLevelSelectUI_Popup_V2:InitData(LvNum, DungeonTypeIconPath)
  if LvNum then
    self.LvNum = LvNum
  end
  if DungeonTypeIconPath then
    self.SysRepeatableDungeonsUI:SetIconAsync(DungeonTypeIconPath, self, self.WidgetBP, "DungeonTypeIcon")
  end
end

function c_UMG_DungeonLevelSelectUI_Popup_V2:OnShow()
  local LvNewPopTitleId = 1010600035 + self.LvNum
  self:SetWidgetLuaBindingLocalizedText("Difficultylevel_Text", LvNewPopTitleId)
  self:SetWidgetLuaBindingLocalizedText("UnlockText_Text", 1010600035)
  local AnimTime = self.WidgetBP.Anim_Common_In_Time or 2.33
  self.AnimInTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.AnimInTimer:Bind(self, self.CloseThisWidget)
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.AnimInTimer:Start(false, AnimTime)
end

function c_UMG_DungeonLevelSelectUI_Popup_V2:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.AnimInTimer then
    self.AnimInTimer = nil
  end
  self.WidgetBP:StopAllAnimations()
end

function c_UMG_DungeonLevelSelectUI_Popup_V2:CloseThisWidget()
  if self.AnimInTimer then
    self.AnimInTimer = nil
  end
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_DungeonLevelSelectUI_Popup_V2
