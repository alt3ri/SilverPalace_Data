local c_UMG_Common_GMErrorCode = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local UIStage = require("ModuleSystem.HotUpdateUIStage")
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local EErrorCodeDialogType = {
  ErrorCode = 1,
  SDKErrorCode = 2,
  VersionUpdateErrorCode = 3,
  CustomInput = 99
}
local ELanguageType = {
  _SP.MultiLanguageManager.Config.LanguageType.c_zh,
  _SP.MultiLanguageManager.Config.LanguageType.c_zhtw,
  _SP.MultiLanguageManager.Config.LanguageType.c_en,
  _SP.MultiLanguageManager.Config.LanguageType.c_ja,
  _SP.MultiLanguageManager.Config.LanguageType.c_ko
}

function c_UMG_Common_GMErrorCode:OnInitialize()
  _SP.Logger.Log("c_UMG_Common_GMErrorCode:OnInitialize")
  if self.CppHandlers and self:OnUnInitialize() == false then
    return false
  end
  self.CppHandlers = {}
  local Widget = self.WidgetBP
  self.CppHandlers[#self.CppHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_ErrorCode.OnClicked, self, self.Button_ErrorCode_OnClicked)
  self.CppHandlers[#self.CppHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_SDKErrorCode.OnClicked, self, self.Button_SDKErrorCode_OnClicked)
  self.CppHandlers[#self.CppHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_VersionUpdateErrorCode.OnClicked, self, self.Button_VersionUpdateErrorCode_OnClicked)
  self.CppHandlers[#self.CppHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_CustomInput.OnClicked, self, self.Button_CustomInput_OnClicked)
  self.CppHandlers[#self.CppHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Exe.OnClicked, self, self.Button_Exe_OnClicked)
  self.CppHandlers[#self.CppHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Close.OnClicked, self, self.Button_Close_OnClicked)
  self.CppHandlers[#self.CppHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ComboBox_ErrorCode.OnSelectionChanged, self, self.OnErrorCodeSelectionChanged)
  self.CppHandlers[#self.CppHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ComboBox_MultiLanguage.OnSelectionChanged, self, self.OnMultiLanguageSelectionChanged)
  self.CppHandlers[#self.CppHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.EditableTextBox_ErrorCode.OnTextCommitted, self, self.OnErrorCodeTextCommitted)
end

function c_UMG_Common_GMErrorCode:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Common_GMErrorCode:OnUnInitialize")
  if self.CppHandlers then
    for i = #self.CppHandlers, 1, -1 do
      local ok, result = pcall(_SP.DelegateEntry.UnRegisterCppMulticastDelegate, _SP.DelegateEntry, self.CppHandlers[i])
      if ok and false ~= result then
        table.remove(self.CppHandlers, i)
      else
        _SP.Logger.LogWarn("[GMErrorCode] failed to release delegate: %s", tostring(result))
      end
    end
    if #self.CppHandlers > 0 then
      return false
    end
    self.CppHandlers = nil
  end
  return true
end

function c_UMG_Common_GMErrorCode:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, self.WidgetName)
  self.WidgetBP.Switcher_Input:SetActiveWidgetIndex(0)
  self:SetErrorCodeComboBoxData(EErrorCodeDialogType.ErrorCode)
  self:SetMultiLanguageComboBoxData()
end

function c_UMG_Common_GMErrorCode:OnHidden()
  self.WidgetBP.ComboBox_ErrorCode:ClearOptions()
  self.WidgetBP.ComboBox_MultiLanguage:ClearOptions()
  _SP.SPUtil.ShowMouseCursor(false, self.WidgetName)
end

function c_UMG_Common_GMErrorCode:OnErrorCodeTextCommitted()
  local NewErrorCodeValue = tonumber(self.WidgetBP.EditableTextBox_ErrorCode:GetText())
  if nil == NewErrorCodeValue then
    self:UpdateErrorCodeEditableText()
    self:ChangeOutputContent("\232\190\147\229\133\165\231\154\132\233\148\153\232\175\175\231\160\129\228\184\141\230\152\175\230\149\176\229\173\151\239\188\140\232\175\183\233\135\141\230\150\176\232\190\147\229\133\165\239\188\129")
    return
  end
  if not self:CheckIsErrorCodeValue(self.ErrorCodeType, NewErrorCodeValue) then
    self:UpdateErrorCodeEditableText()
    self:ChangeOutputContent("\232\190\147\229\133\165\231\154\132\233\148\153\232\175\175\231\160\129\228\184\141\229\144\136\230\179\149\239\188\140\232\175\183\233\135\141\230\150\176\232\190\147\229\133\165\239\188\129")
    return
  end
  local ErrorCodeEnumKey = self:GetErrorCodeEnumKey(self.ErrorCodeType, NewErrorCodeValue)
  self.WidgetBP.ComboBox_ErrorCode:SetSelectedOption(ErrorCodeEnumKey)
  self:UpdateErrorCodeEditableText()
end

function c_UMG_Common_GMErrorCode:OnErrorCodeSelectionChanged()
  self:UpdateErrorCodeEditableText()
end

function c_UMG_Common_GMErrorCode:OnMultiLanguageSelectionChanged()
  local MultiLanguageName = self.WidgetBP.ComboBox_MultiLanguage:GetSelectedOption()
  local MultiLanguageIndex = self:GetMultiLanguageDialogType(MultiLanguageName)
  if nil == MultiLanguageIndex then
    return
  end
  _SP.UIManager:SwitchLanguageType(MultiLanguageName)
  self:ChangeOutputContent("\229\136\135\230\141\162\232\175\173\232\168\128\230\136\144\229\138\159, \232\175\173\232\168\128\228\184\186\239\188\154" .. MultiLanguageName)
end

function c_UMG_Common_GMErrorCode:Button_ErrorCode_OnClicked()
  self.WidgetBP.CheckBox_UseStartup:SetIsChecked(false)
  self.WidgetBP.Switcher_Input:SetActiveWidgetIndex(0)
  self:SetErrorCodeComboBoxData(EErrorCodeDialogType.ErrorCode)
end

function c_UMG_Common_GMErrorCode:Button_SDKErrorCode_OnClicked()
  self.WidgetBP.CheckBox_UseStartup:SetIsChecked(false)
  self.WidgetBP.Switcher_Input:SetActiveWidgetIndex(0)
  self:SetErrorCodeComboBoxData(EErrorCodeDialogType.SDKErrorCode)
end

function c_UMG_Common_GMErrorCode:Button_VersionUpdateErrorCode_OnClicked()
  self.WidgetBP.CheckBox_UseStartup:SetIsChecked(true)
  self.WidgetBP.Switcher_Input:SetActiveWidgetIndex(0)
  self:SetErrorCodeComboBoxData(EErrorCodeDialogType.VersionUpdateErrorCode)
end

function c_UMG_Common_GMErrorCode:Button_CustomInput_OnClicked()
  self.WidgetBP.CheckBox_UseStartup:SetIsChecked(false)
  self.WidgetBP.Switcher_Input:SetActiveWidgetIndex(1)
  self.ErrorCodeType = EErrorCodeDialogType.CustomInput
  self:ChangeOutputContent("\229\183\178\229\136\135\230\141\162\232\135\170\231\148\177\230\181\139\232\175\149\232\190\147\229\133\165\230\168\161\229\188\143\239\188\140\232\175\183\229\156\168\232\190\147\229\133\165\230\161\134\229\134\133\232\190\147\229\133\165\232\135\170\229\174\154\228\185\137\229\134\133\229\174\185\229\146\140\230\160\135\233\162\152")
end

function c_UMG_Common_GMErrorCode:Button_Exe_OnClicked()
  if not _SP.GMSystem then
    self:ChangeOutputContent("\230\137\190\228\184\141\229\136\176 GM System, \232\175\183\232\129\148\231\179\187\231\168\139\229\186\143")
    return
  end
  if self.ErrorCodeType ~= EErrorCodeDialogType.CustomInput then
    self:ExeErrorCodeDialog()
    return
  end
  self:ExeCustomDialog()
end

function c_UMG_Common_GMErrorCode:Button_Close_OnClicked()
  local GMSubmodule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if GMSubmodule then
    GMSubmodule:CloseErrorCodeDialogTest()
  end
end

function c_UMG_Common_GMErrorCode:ExeCustomDialog()
  local Param = {
    self.WidgetBP.EBox_CustomContent:GetText(),
    self.WidgetBP.EBox_CustomTitle:GetText(),
    self.WidgetBP.CheckBox_UseStartup:IsChecked() and 1 or 0
  }
  _SP.GMSystem:DebugCustomDialog(Param)
end

function c_UMG_Common_GMErrorCode:ExeErrorCodeDialog()
  if self.ErrorCode == nil then
    self:ChangeOutputContent("\232\175\183\229\133\136\233\128\137\230\139\169\230\136\150\232\190\147\229\133\165\233\148\153\232\175\175\231\160\129")
    return
  end
  local ErrorCodeType = self.ErrorCodeType
  local TitleIndex = self.WidgetBP.EBox_CustomTitle:GetText()
  local UseStartup = self.WidgetBP.CheckBox_UseStartup:IsChecked() and 1 or 0
  local Param = {
    self.ErrorCode,
    TitleIndex,
    UseStartup
  }
  if ErrorCodeType == EErrorCodeDialogType.ErrorCode then
    _SP.GMSystem:DebugErrorCodeDialog(Param)
  elseif ErrorCodeType == EErrorCodeDialogType.SDKErrorCode then
    _SP.GMSystem:DebugStoreSDKErrorCodeDialog(Param)
  elseif ErrorCodeType == EErrorCodeDialogType.VersionUpdateErrorCode then
    _SP.GMSystem:DebugVersionUpdateErrorCodeDialog(Param)
  end
  self:ChangeOutputContent("\229\183\178\230\137\167\232\161\140\230\137\147\229\188\128\229\188\185\231\170\151, \233\148\153\232\175\175\231\160\129\231\177\187\229\158\139\228\184\186\239\188\154" .. tostring(self:GetErrorCodeDialogTypeName(self.ErrorCodeType)) .. ", \233\148\153\232\175\175\231\160\129\228\184\186\239\188\154" .. tostring(self.ErrorCode))
end

function c_UMG_Common_GMErrorCode:UpdateErrorCodeEditableText()
  local ErrorCodeEnum = self:GetErrorCodeEnum(self.ErrorCodeType)
  local ErrorCode = ErrorCodeEnum[self.WidgetBP.ComboBox_ErrorCode:GetSelectedOption()]
  self.WidgetBP.EditableTextBox_ErrorCode:SetText(tostring(ErrorCode))
  self.ErrorCode = ErrorCode
  self:ChangeOutputContent("\229\189\147\229\137\141\233\148\153\232\175\175\231\160\129\231\177\187\229\158\139\228\184\186\239\188\154" .. tostring(self:GetErrorCodeDialogTypeName(self.ErrorCodeType)) .. ", \233\148\153\232\175\175\231\160\129\228\184\186\239\188\154" .. tostring(ErrorCode))
end

function c_UMG_Common_GMErrorCode:SetMultiLanguageComboBoxData()
  local ComboBox_MultiLanguage = self.WidgetBP.ComboBox_MultiLanguage
  ComboBox_MultiLanguage:ClearOptions()
  for k, v in pairs(ELanguageType) do
    ComboBox_MultiLanguage:AddOption(v)
  end
  local CurrentLanguage = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingConfigEnum.MultiLanguage)
  ComboBox_MultiLanguage:SetSelectedOption(ELanguageType[CurrentLanguage])
end

function c_UMG_Common_GMErrorCode:SetErrorCodeComboBoxData(ErrorCodeType)
  local ComboBox_ErrorCode = self.WidgetBP.ComboBox_ErrorCode
  local ComboBoxData = self:GetErrorCodeEnum(ErrorCodeType)
  ComboBox_ErrorCode:ClearOptions()
  for k, v in pairs(ComboBoxData) do
    ComboBox_ErrorCode:AddOption(k)
  end
  ComboBox_ErrorCode:SetSelectedIndex(0)
end

function c_UMG_Common_GMErrorCode:ChangeOutputContent(Content)
  self.WidgetBP.Text_Output:SetText(Content)
end

function c_UMG_Common_GMErrorCode:CheckIsErrorCodeValue(ErrorCodeType, ErrorCodeValue)
  local ErrorCodeEnum = self:GetErrorCodeEnum(ErrorCodeType)
  for k, v in pairs(ErrorCodeEnum) do
    if v == ErrorCodeValue then
      return true
    end
  end
  return false
end

function c_UMG_Common_GMErrorCode:GetErrorCodeEnumKey(ErrorCodeType, ErrorCodeValue)
  local ErrorCodeEnum = self:GetErrorCodeEnum(ErrorCodeType)
  for k, v in pairs(ErrorCodeEnum) do
    if v == ErrorCodeValue then
      return k
    end
  end
  return nil
end

function c_UMG_Common_GMErrorCode:GetErrorCodeEnum(ErrorCodeType)
  local ErrorCodeEnum = {}
  self.ErrorCodeType = ErrorCodeType
  if ErrorCodeType == EErrorCodeDialogType.ErrorCode then
    ErrorCodeEnum = ProtoCommMacroEnum.EnmTextCode
  elseif ErrorCodeType == EErrorCodeDialogType.SDKErrorCode then
    ErrorCodeEnum = {
      [40013] = 40013,
      [40016] = 40016,
      [40019] = 40019,
      [40011] = 40011,
      [40014] = 40014,
      [40015] = 40015,
      [40017] = 40017,
      [40018] = 40018,
      [40020] = 40020
    }
  elseif ErrorCodeType == EErrorCodeDialogType.VersionUpdateErrorCode then
    ErrorCodeEnum = UIStage
  end
  return ErrorCodeEnum
end

function c_UMG_Common_GMErrorCode:GetErrorCodeDialogTypeName(ErrorCodeType)
  for k, v in pairs(EErrorCodeDialogType) do
    if v == ErrorCodeType then
      return k
    end
  end
  return nil
end

function c_UMG_Common_GMErrorCode:GetMultiLanguageDialogType(MultiLanguageName)
  for k, v in pairs(ELanguageType) do
    if v == MultiLanguageName then
      return k
    end
  end
  return nil
end

return c_UMG_Common_GMErrorCode
