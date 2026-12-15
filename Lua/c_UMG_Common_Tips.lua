local c_UMG_Common_Tips = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

local function IsGamepadInput()
  return 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
end

function c_UMG_Common_Tips:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UniFallView_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_Tips_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UniFallView_Tips_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UniFallView_Tips_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.Data = nil
  self.btnBinds = {}
  self.bindInit = nil
  self.bindRelease = nil
  self.bindListFinish = nil
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName or "UMG_Common_Tips")
end

function c_UMG_Common_Tips:OnUnInitialize()
  self:ClearEntryBind()
  self.Data = nil
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Common_Tips:OnShow()
  self:TrySwitchFocusToTips()
end

function c_UMG_Common_Tips:OnHidden()
end

function c_UMG_Common_Tips:SetShowData(...)
  local data = (...)
  if type(data) ~= "table" then
    _SP.Logger.LogWarn("[c_UMG_Common_Tips:SetShowData] invalid data")
    return
  end
  self.Data = data
  self:ApplyNavigationContextId()
  if "table" ~= type(self.Data.OptionList) then
    _SP.Logger.LogWarn("[c_UMG_Common_Tips:SetShowData] self.Data.OptionList invalid")
    self.Data.OptionList = {}
  end
  if "table" ~= type(self.Data.RedDotInfoList) then
    self.Data.RedDotInfoList = {}
  end
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.RedDotHandleMap = self.RedDotHandleMap or {}
  local TipsList = self.WidgetBP and self.WidgetBP.UniFallView_Tips
  if not TipsList then
    _SP.Logger.LogWarn("[c_UMG_Common_Tips:SetShowData] UniFallView_Tips missing")
    return
  end
  self:ClearEntryBind()
  TipsList:ClearItems()
  self.bindInit = _SP.DelegateEntry:RegisterEntryInitializedDelegate(TipsList.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.bindRelease = _SP.DelegateEntry:RegisterEntryInitializedDelegate(TipsList.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.bindListFinish = _SP.DelegateEntry:RegisterMulticastCPPDelegate(TipsList.BP_OnListInitFinished, self, self.OnListInitFinished)
  TipsList:BP_SetListItems(#self.Data.OptionList)
end

function c_UMG_Common_Tips:ApplyNavigationContextId()
  local Id = self.Data and self.Data.NavigationContextId
  if nil == Id or not self.WidgetBP then
    return
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, Id, false)
end

function c_UMG_Common_Tips:ClearEntryBind()
  for _, BindID in pairs(self.btnBinds or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
  end
  self.btnBinds = {}
  if self.RedDotUIModule then
    for Index, RegisterID in pairs(self.RedDotHandleMap or {}) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
      self.RedDotHandleMap[Index] = nil
    end
  end
  if self.bindInit then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindInit)
    self.bindInit = nil
  end
  if self.bindRelease then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindRelease)
    self.bindRelease = nil
  end
  if self.bindListFinish then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindListFinish)
    self.bindListFinish = nil
  end
end

function c_UMG_Common_Tips:OnEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    return
  end
  local OptionList = self.Data and self.Data.OptionList
  local ConfigID = OptionList and OptionList[Index]
  if nil == ConfigID then
    _SP.Logger.LogWarn(string.format("[c_UMG_Common_Tips:OnEntryInitialized] ConfigID nil Index=%s", tostring(Index)))
    return
  end
  local Row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CommonListTipsTable, ConfigID)
  if not Row then
    _SP.Logger.LogWarn(string.format("[c_UMG_Common_Tips:OnEntryInitialized] row missing ID=%s", tostring(ConfigID)))
    return
  end
  local Desc = Row.Desc
  local Text = ""
  if type(Desc) == "number" then
    Text = _SP.MultiLanguageManager:GetLanguageTransData(Desc) or ""
  elseif nil ~= Desc then
    Text = tostring(Desc)
  end
  if Widget.Text_Info then
    Widget.Text_Info:SetText(Text)
  end
  local IconPath = Row.Icon
  local bHasIcon = "string" == type(IconPath) and "" ~= IconPath
  if Widget.Img_Info then
    if bHasIcon then
      Widget.Img_Info:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if self.IconLoader then
        self.IconLoader:LoadIcon(IconPath, self, self.OnListLoadIcon, self.WidgetBP.UniFallView_Tips, Index, "Img_Info")
      end
    else
      Widget.Img_Info:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  if Widget.Img_Line then
    local bLast = Index == #OptionList
    Widget.Img_Line:SetVisibility(bLast and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
  Widget:SetVisibility(UE.ESlateVisibility.Visible)
  if self.btnBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.btnBinds[Index])
  end
  self.btnBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, function()
    self:OnClickedOption(ConfigID)
  end)
  if self.RedDotUIModule and Widget.UMG_Common_RedDot then
    if self.RedDotHandleMap[Index] then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotHandleMap[Index])
      self.RedDotHandleMap[Index] = nil
    end
    local RedDotInfo = self.Data and self.Data.RedDotInfoList and self.Data.RedDotInfoList[Index]
    if RedDotInfo and RedDotInfo.RedDotConfigType then
      self.RedDotHandleMap[Index] = self.RedDotUIModule:RegisterRedDotWidget(RedDotInfo.RedDotConfigType, Widget.UMG_Common_RedDot, RedDotInfo.DynamicID)
    end
  end
end

function c_UMG_Common_Tips:OnEntryReleased(DelegateID, Index, Widget)
  local NewIndex = Index + 1
  if self.btnBinds[NewIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.btnBinds[NewIndex])
    self.btnBinds[NewIndex] = nil
  end
  if self.RedDotUIModule and self.RedDotHandleMap and self.RedDotHandleMap[NewIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotHandleMap[NewIndex])
    self.RedDotHandleMap[NewIndex] = nil
  end
end

function c_UMG_Common_Tips:OnListInitFinished()
  self:TrySwitchFocusToTips()
end

function c_UMG_Common_Tips:TrySwitchFocusToTips()
  if not IsGamepadInput() then
    return
  end
  local TipsList = self.WidgetBP and self.WidgetBP.UniFallView_Tips
  if not TipsList then
    if self.WidgetBP then
      _SP.UIManager:SwitchFocus(self.WidgetBP)
    end
    return
  end
  if TipsList.BP_SetSelectedItem then
    TipsList:BP_SetSelectedItem(0)
  end
  _SP.UIManager:SwitchFocus(TipsList)
end

function c_UMG_Common_Tips:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    self:CloseFloatingWindow()
    return true
  end
  return false
end

function c_UMG_Common_Tips:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  if not Texture or not ListWidget then
    return
  end
  local EntryWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not EntryWidget or not EntryWidget[WidgetName] then
    return
  end
  EntryWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_Common_Tips:OnClickedOption(ConfigID)
  local Cb = self.Data and self.Data.OnOptionSelected
  if type(Cb) == "function" then
    Cb(ConfigID)
  end
  self:CloseFloatingWindow()
end

function c_UMG_Common_Tips:CloseFloatingWindow()
  local GFP = self:GetOtherSubModule("GlobalFloatingPrompt")
  if GFP then
    GFP:CloseFloatingWindow()
  end
end

return c_UMG_Common_Tips
