local c_UMG_Common_GMMultiLanguage = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

local function ReleaseHandle(Handles, Index)
  local Handle = Handles[Index]
  if nil == Handle then
    return true
  end
  local ok, result = pcall(_SP.DelegateEntry.UnRegisterCppMulticastDelegate, _SP.DelegateEntry, Handle)
  if ok and false ~= result then
    Handles[Index] = nil
    return true
  end
  _SP.Logger.LogWarn("[GMMultiLanguage] failed to release delegate: %s", tostring(result))
  return false
end

function c_UMG_Common_GMMultiLanguage:OnInitialize()
  if self.RetBtnHandlers and self:OnUnInitialize() == false then
    return false
  end
  self.IsTearingDown = false
  self.LanguageType = {
    _SP.MultiLanguageManager.Config.LanguageType.c_zh,
    _SP.MultiLanguageManager.Config.LanguageType.c_zhtw,
    _SP.MultiLanguageManager.Config.LanguageType.c_en,
    _SP.MultiLanguageManager.Config.LanguageType.c_ja,
    _SP.MultiLanguageManager.Config.LanguageType.c_ko
  }
  local LanguageInfo = {}
  local TextInfo = self.WidgetBP.TextBlock_Language:GetText()
  for s in string.gmatch(TextInfo, "[^|]+") do
    table.insert(LanguageInfo, s)
  end
  local LanguageType = {}
  local TypeStr = self.WidgetBP.TextBlock_Type:GetText()
  for s in string.gmatch(TypeStr, "[^|]+") do
    table.insert(LanguageType, s)
  end
  self.RetBtnHandlers = {}
  self.RetBtnHandlers.ListItemHandlers = {}
  self.RetBtnHandlers[#self.RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Language.BP_OnEntryInitialized, self, self.OnItemInitialized, LanguageInfo, LanguageType)
  self.WidgetBP.UniFallView_Language:BP_SetListItems(#LanguageInfo + 1)
end

function c_UMG_Common_GMMultiLanguage:OnItemInitialized(DeleID, index, widget, LanguageInfo, LanguageType)
  if self.IsTearingDown then
    return
  end
  if not ReleaseHandle(self.RetBtnHandlers.ListItemHandlers, index + 1) then
    return false
  end
  if 0 == index then
    widget.TextBlock_Title:SetText("\229\133\179\233\151\173")
    self.RetBtnHandlers.ListItemHandlers[index + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Button_Debug.OnClicked, self, self.OnCloseBtnClicked)
  else
    widget.TextBlock_Title:SetText(LanguageInfo[index])
    self.RetBtnHandlers.ListItemHandlers[index + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Button_Debug.OnClicked, self, self.OnLanguageBtnClicked, LanguageType[index])
  end
end

function c_UMG_Common_GMMultiLanguage:OnLanguageBtnClicked(DeleID, Type)
  _SP.UIManager:SwitchLanguageType(Type)
end

function c_UMG_Common_GMMultiLanguage:OnCloseBtnClicked(DeleID)
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Common_GMMultiLanguage:OnUnInitialize()
  self.IsTearingDown = true
  local released = true
  if self.RetBtnHandlers then
    for i in pairs(self.RetBtnHandlers) do
      if type(i) == "number" and not ReleaseHandle(self.RetBtnHandlers, i) then
        released = false
      end
    end
    local ListItemHandlers = self.RetBtnHandlers.ListItemHandlers
    if ListItemHandlers then
      for i in pairs(ListItemHandlers) do
        if not ReleaseHandle(ListItemHandlers, i) then
          released = false
        end
      end
      if next(ListItemHandlers) == nil then
        self.RetBtnHandlers.ListItemHandlers = nil
      end
    end
    if released then
      self.RetBtnHandlers = nil
    end
  end
  return released
end

function c_UMG_Common_GMMultiLanguage:OnShow()
end

function c_UMG_Common_GMMultiLanguage:OnHidden()
end

return c_UMG_Common_GMMultiLanguage
