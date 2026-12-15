local UIMouseCursorManager = {}

function UIMouseCursorManager:OnConstruct()
  self.MouseCursorStyleEnumToStyleInfo = {}
  self.MouseCursorLoadInfoMap = {}
  self.RegisteredTagMap = {}
  self.CurrentMouseCursorStyle = _SP.DataManager.DataEnumTypeConfig.ESoftMouseCursorStyle.None
end

function UIMouseCursorManager:OnInitialize()
  self:_InitDataFromMouseCursorStyleTable()
end

function UIMouseCursorManager:OnUnInitialize()
  self:_ReleaseAllUILoadHandle()
end

function UIMouseCursorManager:OnUIPoolReleasedForLevelSwitch()
  self:ResetMouseCursorStyle()
  self.MouseCursorLoadInfoMap = {}
  self.RegisteredTagMap = {}
end

function UIMouseCursorManager:ResetMouseCursorStyle()
  self:_UpdateSoftwareMouseCursorWidget(_SP.DataManager.DataEnumTypeConfig.ESoftMouseCursorStyle.None, nil)
end

function UIMouseCursorManager:SetSoftwareMouseCursorWidget(UserWidget)
  local DPIScale = UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  _SP.UIManager:SetDefaultTypeSoftwareMouseCursorWidgetWithScale(UserWidget, DPIScale)
end

function UIMouseCursorManager:LoadMouseCursorStyleByTag(Tag, ESoftMouseCursorStyle)
  if ESoftMouseCursorStyle == _SP.DataManager.DataEnumTypeConfig.ESoftMouseCursorStyle.None then
    self:ResetMouseCursorStyle()
    return
  end
  if not self.RegisteredTagMap[Tag] then
    self.RegisteredTagMap[Tag] = {}
  end
  if self:_LoadMouseCursor(ESoftMouseCursorStyle) then
    self.RegisteredTagMap[Tag][ESoftMouseCursorStyle] = true
    self.MouseCursorLoadInfoMap[ESoftMouseCursorStyle].RefCount = self.MouseCursorLoadInfoMap[ESoftMouseCursorStyle].RefCount + 1
  end
end

function UIMouseCursorManager:ReleaseAllMouseCursorWidgetByTag(Tag)
  if not self.RegisteredTagMap[Tag] then
    return
  end
  self:ResetMouseCursorStyle()
  for CursorStyle, _ in pairs(self.RegisteredTagMap[Tag]) do
    if self.MouseCursorLoadInfoMap[CursorStyle] then
      self.MouseCursorLoadInfoMap[CursorStyle].RefCount = self.MouseCursorLoadInfoMap[CursorStyle].RefCount - 1
      if self.MouseCursorLoadInfoMap[CursorStyle].RefCount < 0 then
        self.MouseCursorLoadInfoMap[CursorStyle].RefCount = 0
      end
      if 0 == self.MouseCursorLoadInfoMap[CursorStyle].RefCount then
        self:_ReleaseMouseCursor(CursorStyle)
      end
    end
  end
  self.RegisteredTagMap[Tag] = nil
end

function UIMouseCursorManager:_InitDataFromMouseCursorStyleTable()
  for _, ConfigInfo in pairs(_SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MouseCursorWidgetStyleTable)) do
    self.MouseCursorStyleEnumToStyleInfo[ConfigInfo.CursorStyle] = {
      CursorStyle = ConfigInfo.CursorStyle,
      WidgetPath = ConfigInfo.WidgetPath,
      WidgetSizeX = ConfigInfo.WidgetSizeX,
      WidgetSizeY = ConfigInfo.WidgetSizeY
    }
  end
end

function UIMouseCursorManager:_LoadMouseCursor(ESoftMouseCursorStyle)
  local StyleInfo = self.MouseCursorStyleEnumToStyleInfo[ESoftMouseCursorStyle]
  if not StyleInfo then
    return
  end
  if not self.MouseCursorLoadInfoMap[StyleInfo.CursorStyle] then
    self.MouseCursorLoadInfoMap[StyleInfo.CursorStyle] = {
      CursorStyle = StyleInfo.CursorStyle,
      RefCount = 0,
      UIPoolHandle = nil,
      Widget = nil,
      bCreating = false
    }
  end
  local LoadInfo = self.MouseCursorLoadInfoMap[StyleInfo.CursorStyle]
  if LoadInfo.UIPoolHandle then
    self:_TryPickAndApplyCursor(LoadInfo)
    return true
  end
  if LoadInfo.bCreating then
    return
  end
  LoadInfo.bCreating = true
  local PoolHandle = _SP.UIManager:CreateUIPool(StyleInfo.WidgetPath, 1, nil, nil, self, self._OnUIMouseWidgetCreated, StyleInfo.CursorStyle)
  if not PoolHandle then
    LoadInfo.bCreating = false
    _SP.Logger.LogWarn("UIMouseCursorManager:_LoadMouseCursor CreateUIPool failed path=%s", tostring(StyleInfo.WidgetPath))
    return
  end
  LoadInfo.UIPoolHandle = PoolHandle
  return true
end

function UIMouseCursorManager:_OnUIMouseWidgetCreated(UIPoolHandle, CursorStyle)
  local LoadInfo = self.MouseCursorLoadInfoMap[CursorStyle]
  if not LoadInfo or not self.MouseCursorStyleEnumToStyleInfo[CursorStyle] then
    if UIPoolHandle then
      _SP.UIManager:DestroyUIPool(UIPoolHandle)
    end
    if LoadInfo then
      self.MouseCursorLoadInfoMap[CursorStyle] = nil
    end
    return
  end
  LoadInfo.bCreating = false
  LoadInfo.UIPoolHandle = UIPoolHandle
  self:_TryPickAndApplyCursor(LoadInfo)
end

function UIMouseCursorManager:_OnUIMousePoolExpansion(handleID)
  for _, LoadInfo in pairs(self.MouseCursorLoadInfoMap) do
    if LoadInfo.UIPoolHandle and LoadInfo.UIPoolHandle.HandleID == handleID then
      self:_TryPickAndApplyCursor(LoadInfo)
      return
    end
  end
end

function UIMouseCursorManager:_TryPickAndApplyCursor(LoadInfo)
  local PoolHandle = LoadInfo.UIPoolHandle
  if not PoolHandle or not PoolHandle:IsCreateFinishedAndIdle() then
    return
  end
  if LoadInfo.Widget then
    self:_UpdateSoftwareMouseCursorWidget(LoadInfo.CursorStyle, LoadInfo.Widget)
    return
  end
  local Widget = PoolHandle:Pick(nil, nil)
  if not Widget then
    _SP.UIManager:ExpandUIPoolAsync(PoolHandle, 1, self, self._OnUIMousePoolExpansion)
    return
  end
  LoadInfo.Widget = Widget
  self:_UpdateSoftwareMouseCursorWidget(LoadInfo.CursorStyle, Widget)
end

function UIMouseCursorManager:_UpdateSoftwareMouseCursorWidget(ESoftMouseCursorStyle, WidgetBP)
  self.CurrentMouseCursorStyle = ESoftMouseCursorStyle
  if not WidgetBP then
    _SP.UIManager:SetDefaultTypeSoftwareMouseCursorWidget(nil)
    return
  end
  local DPIScale = UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  _SP.UIManager:SetDefaultTypeSoftwareMouseCursorWidgetWithScale(WidgetBP, DPIScale)
end

function UIMouseCursorManager:_ReleaseMouseCursor(ESoftMouseCursorStyle)
  local LoadInfo = self.MouseCursorLoadInfoMap[ESoftMouseCursorStyle]
  if not LoadInfo then
    return
  end
  if LoadInfo.Widget and LoadInfo.UIPoolHandle then
    LoadInfo.UIPoolHandle:Push(LoadInfo.Widget)
    LoadInfo.Widget = nil
  end
  if LoadInfo.UIPoolHandle then
    _SP.UIManager:DestroyUIPool(LoadInfo.UIPoolHandle)
    LoadInfo.UIPoolHandle = nil
  end
  self.MouseCursorLoadInfoMap[ESoftMouseCursorStyle] = nil
end

function UIMouseCursorManager:_ReleaseAllUILoadHandle()
  for CursorStyle, _ in pairs(self.MouseCursorLoadInfoMap) do
    self:_ReleaseMouseCursor(CursorStyle)
  end
  self.MouseCursorLoadInfoMap = {}
end

return UIMouseCursorManager
