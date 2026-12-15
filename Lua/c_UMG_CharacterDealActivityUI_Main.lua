local c_UMG_CharacterDealActivityUI_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterDealActivityUI_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Claim = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Owned = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Short_Black_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Short_Gold_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.CharacterDealActivityUISystem = self:GetSubModuleSystem("CharacterDealActivityUISystem")
  self.ActivityIcons = {}
  self.CharacterData = {}
  self.CountdownTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.CountdownTimer:Bind(self, self.UpdateCountdown)
end

function c_UMG_CharacterDealActivityUI_Main:OnUnInitialize()
  self.CountdownTimer:UnBind()
end

function c_UMG_CharacterDealActivityUI_Main:OnShow()
  self.CountdownTimer:Reset()
  self.CountdownTimer:Start(true, 0.1)
  self.CharacterDealActivityUISystem:UpdateNewMarkState()
  self.CharacterDealActivityUISystem:BuildUIShowData()
  self:RefreshUI()
  self:AddOperation()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_CharacterDealActivityUI_Main:OnHidden()
  self.CountdownTimer:Pause()
  self:RemoveOperation()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
    self.OnDeviceChangedHandle = nil
  end
end

function c_UMG_CharacterDealActivityUI_Main:OnCountdownTick(DeltaTime)
end

function c_UMG_CharacterDealActivityUI_Main:OnLoadActivityIcon(DelegateID, Image, Widget, ElementIconPath)
  _SP.LoadManager:ReleaseLoadHandle(DelegateID)
  if Image and Widget then
    Widget:SetBrushFromTexture(Image)
    self.ActivityIcons[ElementIconPath] = Image
  end
end

function c_UMG_CharacterDealActivityUI_Main:RefreshUI()
  local UIShowData = self.CharacterDealActivityUISystem:GetUIShowData()
  self:SetWidgetLuaBindingLocalizedText("Text_Title", UIShowData.Text_Title)
  self:SetWidgetLuaBindingLocalizedText("Text_Claim", UIShowData.Text_Claim)
  self:SetWidgetLuaBindingLocalizedText("Text_Owned", UIShowData.Text_Owned, nil, tostring(UIShowData.MoneySum))
  self:SetWidgetLuaBindingLocalizedText("Text_Subtitle", UIShowData.Text_Subtitle)
  self:SetWidgetLuaBindingLocalizedText("Text_CD", 1030000221)
  local ActiveRedPoint = UIShowData.ActiveRedPoint
  self.WidgetBP.Panel_Prompt:SetVisibility(1 == ActiveRedPoint.RoleRedPoint and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local CharacterData = self.CharacterDealActivityUISystem:GetCharacterDataByID()
  local IdentityText = _SP.MultiLanguageManager:GetLanguageTransData(CharacterData.Identity_Type + 1600001000)
  local IdentityWhiteIconPath = CharacterData.IdentityWhiteIconPath
  self:SetWidgetLuaBindingLocalizedText("Txt_Identity", CharacterData.Identity_Type + 1600001000)
  self:SetWidgetLuaBindingLocalizedText("Txt_NameTitle", CharacterData.Name)
  self:SetWidgetLuaBindingValue("Txt_Identity", IdentityText)
  local ElementData = CharacterData.ElementData
  self.CharacterData = CharacterData
  self.CharacterDealActivityUISystem:UpdateTabRedPoint()
end

function c_UMG_CharacterDealActivityUI_Main:UpdateCountdown()
  local TimeStr = self.CharacterDealActivityUISystem:GetTimeStr()
  self:SetWidgetLuaBindingValue("Text_CD", TimeStr)
end

function c_UMG_CharacterDealActivityUI_Main:Button_Short_Black_OnClicked()
  local PopupModule = self:GetOtherSubModule("Popup")
  local UIShowData = self.CharacterDealActivityUISystem:GetUIShowData()
  if PopupModule and UIShowData.MoneyItemID then
    local Args = {
      ItemListIds = {
        UIShowData.MoneyItemID
      },
      CurClickIndex = 1
    }
    local PopupSystem = PopupModule:GetSubModuleSystem("PopupSystem")
    PopupSystem:OnShowPropsTips(Args, "CharacterDealActivityUI")
  end
end

function c_UMG_CharacterDealActivityUI_Main:Button_Short_Gold_OnClicked()
  local UIShowData = self.CharacterDealActivityUISystem:GetUIShowData()
  local CharacterLimitInfo = UIShowData.CharacterLimitInfo
  if CharacterLimitInfo.hasItem then
    self:Btn_Search_OnClicked()
  else
    _SP.SystemFunctionController:ExecuteSystemJump(UIShowData.JumpSys, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
  end
end

function c_UMG_CharacterDealActivityUI_Main:Btn_Search_OnClicked()
  if not _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterShow) then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      local PopupSystem = PopupModule:GetSubModuleSystem("PopupSystem")
      if PopupSystem then
        PopupSystem:ShowToastWidgetByID(1010900093)
      end
    end
    return
  end
  if _SP.SPUtil.CountTableNum(self.CharacterData) > 0 then
    _SP.SystemFunctionController:SwitchGroupByUserOperation("MainHUD_CharacterShow", {
      CharacterID = self.CharacterData.CharacterID
    }, "Preview")
  end
end

function c_UMG_CharacterDealActivityUI_Main:OnKeyHappened_UIManager(IsPressed, UIInputEvent)
  if true == IsPressed then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_X then
      self:Button_Short_Gold_OnClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y then
      self:Button_Short_Black_OnClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
      self:Btn_Search_OnClicked()
      return true
    end
  end
  return false
end

function c_UMG_CharacterDealActivityUI_Main:OnInputDeviceChanged(InputDevice)
  local UIShowData = self.CharacterDealActivityUISystem:GetUIShowData()
  if 2 == InputDevice then
    self:SetWidgetLuaBindingValue("Button_Short_Gold_Text", "<img id=\"Gamepad_FaceButton_Left\"/>" .. _SP.MultiLanguageManager:GetLanguageTransData(UIShowData.Button_Short_Gold_Text))
    self:SetWidgetLuaBindingValue("Button_Short_Black_Text", "<img id=\"Gamepad_FaceButton_Top\"/>" .. _SP.MultiLanguageManager:GetLanguageTransData(UIShowData.Button_Short_Black_Text))
    self:SetWidgetLuaBindingValue("SwitcherIndex", 2)
  else
    self:SetWidgetLuaBindingLocalizedText("Button_Short_Gold_Text", UIShowData.Button_Short_Gold_Text)
    self:SetWidgetLuaBindingLocalizedText("Button_Short_Black_Text", UIShowData.Button_Short_Black_Text)
    self:SetWidgetLuaBindingValue("SwitcherIndex", 0)
  end
end

function c_UMG_CharacterDealActivityUI_Main:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_CharacterDealActivityUI_Main:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.OverlaySlot_HandleDisplay:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationListGamepad = {
    {DescID = 1000012122}
  }
  Controller:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_CharacterDealActivityUI_Main:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

return c_UMG_CharacterDealActivityUI_Main
