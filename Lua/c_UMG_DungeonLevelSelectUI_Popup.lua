local c_UMG_DungeonLevelSelectUI_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DungeonLevelSelectUI_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    LvNewPopTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LvNewPopDesc = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.SysRepeatableDungeonsUI = self.ParentSubModule:GetSubModuleSystem("DungeonLevelSelectUI")
  self.LvNum = 0
end

function c_UMG_DungeonLevelSelectUI_Popup:OnCoreTick(DeltaTime)
  if self.AnimInTimer then
    self.AnimInTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_DungeonLevelSelectUI_Popup:OnUnInitialize()
end

function c_UMG_DungeonLevelSelectUI_Popup:InitData(LvNum, DungeonTypeIconPath)
  if LvNum then
    self.LvNum = LvNum
  end
  if DungeonTypeIconPath then
    self.SysRepeatableDungeonsUI:SetIconAsync(DungeonTypeIconPath, self, self.WidgetBP, "DungeonTypeIcon")
  end
end

function c_UMG_DungeonLevelSelectUI_Popup:OnShow()
  local LvNewPopTitleId = 1010600035 + self.LvNum
  self:SetWidgetLuaBindingLocalizedText("LvNewPopTitle", LvNewPopTitleId)
  self:SetWidgetLuaBindingLocalizedText("LvNewPopDesc", 1010600035)
  local AnimTime = self.WidgetBP.Anim_Common_In_Time or 2.33
  self.AnimInTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.AnimInTimer:Bind(self, self.CloseThisWidget)
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.AnimInTimer:Start(false, AnimTime)
end

function c_UMG_DungeonLevelSelectUI_Popup:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.AnimInTimer then
    self.AnimInTimer = nil
  end
  self.WidgetBP:StopAllAnimations()
end

function c_UMG_DungeonLevelSelectUI_Popup:CloseThisWidget()
  if self.AnimInTimer then
    self.AnimInTimer = nil
  end
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_DungeonLevelSelectUI_Popup
