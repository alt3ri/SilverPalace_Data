local c_UMG_WPUI_Entrance_Tips = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_Entrance_Tips:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_NewSubTipsLevel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_NewSubTipsContent = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UISystem = self:GetSubModuleSystem("WantedPosterEntranceUISystem")
end

function c_UMG_WPUI_Entrance_Tips:OnUnInitialize()
end

function c_UMG_WPUI_Entrance_Tips:OnShow()
  local NewSubLevelText = self.UISystem:GetNewSubLevelText()
  self:SetWidgetLuaBindingLocalizedText("Text_NewSubTipsLevel", 1910000145, nil, NewSubLevelText)
  self:SetWidgetLuaBindingLocalizedText("Text_NewSubTipsContent", 1910000146)
  self.AnimInTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.AnimInTimer:Bind(self, self.StartAnimEndEvent)
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.AnimInTimer:Start(false, 1)
end

function c_UMG_WPUI_Entrance_Tips:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.AnimInTimer then
    self.AnimInTimer = nil
  end
end

function c_UMG_WPUI_Entrance_Tips:StartAnimEndEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_WPUI_Entrance_Tips:OnCoreTick(DeltaTime)
  if self.AnimInTimer then
    self.AnimInTimer:TickEvent(DeltaTime)
  end
end

return c_UMG_WPUI_Entrance_Tips
