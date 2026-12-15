local fallviewdelegatetable = require("Global.Common.FallViewDelegateTable")
local c_UMG_WP_HilbertActivatorBag_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_HilbertActivatorBag_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_DragHover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Deco_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Deco_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_3_WidgetSwitcher_Quality_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Avatar_3_Panel_Cost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_3_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Avatar_3_Panel_Dot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_3_UMG_WP_HilbertInputHint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_3_1_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_3_2_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_3_3_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Deco_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_2_WidgetSwitcher_Quality_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Avatar_2_Panel_Cost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_2_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Avatar_2_Panel_Dot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_2_UMG_WP_HilbertInputHint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_2_1_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_2_2_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_2_3_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Deco_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_4_WidgetSwitcher_Quality_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Avatar_4_Panel_Cost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_4_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Avatar_4_Panel_Dot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_4_UMG_WP_HilbertInputHint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_4_3_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_4_2_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_4_1_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_1_2_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_1_1_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_1_3_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Head_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AutoSet_Btn_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slot_1_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ActivatorCard_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ActivatorCard_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bg_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_4_Text_Consume_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Avatar_2_Text_Consume_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Avatar_3_Text_Consume_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slot_3_1_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AutoSet_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.UISystem = self:GetSubModuleSystem("HilbertActivatorBagSystem")
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2 : PlayerDetailDataModule is nil")
    return
  end
  self.CharacterDataSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.CharacterDataSystem then
    _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2 : CharacterDataSystem is nil")
    return
  end
  self.PopupModule = self:GetOtherSubModule("Popup")
  if not self.PopupModule then
    _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2 : PopupModule is nil")
    return
  end
  self.RefreshGemDataHandle = self.UISystem.OnEventRefreshGemData:Register(self, self.OnRefreshGemData)
  self.ClearSelectedHandle = self.UISystem.OnEventClearSelectedData:Register(self, self.OnClearSelected)
  self.GemAutoStateHandle = self.UISystem:RegisterGemAutoEquipOffDataDelegate(self, self.OnRefreshGemAutoState)
  self.ActivatorListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Unifall_Activator.BP_OnEntryInitialized, self, self.OnActivatorListInitialized)
  self.ActivatorListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Unifall_Activator.BP_OnEntryReleased, self, self.OnActivatorListReleased)
  self.AC_TopController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.ActivatorCard_Top)
  self.AC_BottomController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.ActivatorCard_Bottom)
  self.btnActivatorListBinds = {}
  self.IsNotAutoSetState = false
  self.FocusBag = false
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:InitButtonsEvent()
end

function c_UMG_WP_HilbertActivatorBag_V2:InitButtonsEvent()
  local characterCount, slotCount = 4, 3
  for i = 1, characterCount do
    for j = 1, slotCount do
      self[table.concat({
        "BindEvent_Slot_",
        i,
        "_",
        j,
        "_Btn_ClickArea_OnClicked"
      })] = function()
        self:OnClickedCharacterSlot(i, j)
      end
      self[table.concat({
        "BindEvent_Slot_",
        i,
        "_",
        j,
        "_Btn_ClickArea_OnPressed"
      })] = function()
        self:OnPressedCharacterSlot(i, j)
      end
      self[table.concat({
        "BindEvent_Slot_",
        i,
        "_",
        j,
        "_Btn_ClickArea_OnHovered"
      })] = function()
        self:OnHoveredCharacterSlot(i, j)
      end
      self[table.concat({
        "BindEvent_Slot_",
        i,
        "_",
        j,
        "_Btn_ClickArea_OnUnhovered"
      })] = function()
        self:OnUnhoveredCharacterSlot(i, j)
      end
    end
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:OnUnInitialize()
  self.UISystem.OnEventRefreshGemData:UnRegister(self.RefreshGemDataHandle)
  self.UISystem.OnEventClearSelectedData:UnRegister(self.ClearSelectedHandle)
  if self.GemAutoStateHandle then
    self.UISystem:UnRegisterGemAutoEquipOffDataDelegate(self.GemAutoStateHandle)
    self.GemAutoStateHandle = nil
  end
  if self.ActivatorListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ActivatorListHandle)
    self.ActivatorListHandle = nil
  end
  if self.ActivatorListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ActivatorListReleasedHandle)
    self.ActivatorListReleasedHandle = nil
  end
  for k, v in pairs(self.btnActivatorListBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v.Clicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(v.Pressed)
    v = nil
  end
  self.btnActivatorListBinds = {}
  if nil ~= self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:OnShow()
  self:BindDynamicController()
  if 1 == self.UISystem.BagType then
    self:CreateCurrencyWidget()
    self:BindDragDelegate()
  end
  self:InitStaticTrans()
  self:InitTeamInfo()
  self:InitBagInfo()
  self:RefreshActivatorCard()
  self:RefreshGemAutoState()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, self.UISystem.BagType - 1, true)
end

function c_UMG_WP_HilbertActivatorBag_V2:OnHidden()
  self:UnBindDynamicController()
  if 1 == self.UISystem.BagType then
    self:ClearCurrencyWidget()
    self:UnbindDragDelegate()
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:BindDynamicController()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  self.ReactorInfoController = PlatformUIModule:GetWidgetController("WantedPoster_ReactorInfo", self.WidgetBP.HUD_Progress)
  if 1 == self.UISystem.BagType then
    self.HilbertHUDInfoController = PlatformUIModule:GetWidgetController("WantedPoster_HUDInfo", self.WidgetBP.HilbertHUDInfo)
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:UnBindDynamicController()
  if self.ReactorInfoController then
    self.ReactorInfoController:Release()
    self.ReactorInfoController = nil
  end
  if 1 == self.UISystem.BagType and self.HilbertHUDInfoController then
    self.HilbertHUDInfoController:Release()
    self.HilbertHUDInfoController = nil
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:BindDragDelegate()
  self.DelegateHandle_OnDragStart = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.DragRegion.OnDragStart, self, self.OnDragStart)
  self.DelegateHandle_OnDragEnd = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.DragRegion.OnDragEnd, self, self.OnDragEnd)
  self.DelegateHandle_OnDragJudgeFail = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.DragRegion.OnDragJudgeFail, self, self.OnDragJudgeFail)
end

function c_UMG_WP_HilbertActivatorBag_V2:UnbindDragDelegate()
  if self.DelegateHandle_OnDragStart then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_OnDragStart)
  end
  if self.DelegateHandle_OnDragEnd then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_OnDragEnd)
  end
  if self.DelegateHandle_OnDragJudgeFail then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_OnDragJudgeFail)
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("AutoSet_Btn_Txt_Title_Text", 1910000236)
  self:SetWidgetLuaBindingLocalizedText("Avatar_2_Text_Consume_Text", 1910000304)
  self:SetWidgetLuaBindingLocalizedText("Avatar_3_Text_Consume_Text", 1910000304)
  self:SetWidgetLuaBindingLocalizedText("Avatar_4_Text_Consume_Text", 1910000304)
  self.WidgetBP.AutoSet_Btn.Key_L:NativeSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001007))
  self.WidgetBP.ActivatorCard_Top.Btn_Dark.Key_Console:NativeSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001003))
  self.WidgetBP.ActivatorCard_Bottom.Btn_Light.Key_Console:NativeSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001004))
end

function c_UMG_WP_HilbertActivatorBag_V2:InitTeamInfo()
  local curTeamList = self.CharacterDataSystem:GetCurrentTeamList()
  if not curTeamList or 0 == _SP.SPUtil.CountTableNum(curTeamList) then
    _SP.Logger.LogFormat(string.format("c_UMG_WP_HilbertActivatorBag_V2:InitTeamInfo GetCurTeamList curTeamList is nil"))
    return
  end
  if 1 == self.UISystem.BagType then
    self:SetWidgetLuaBindingValue("AutoSet_Btn_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Bg_Mask_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Slot_Info_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("AutoSet_Btn_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Bg_Mask_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Slot_Info_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if curTeamList[1] and 0 ~= curTeamList[1] then
    local CharacterBaseInfo = self.CharacterDataSystem:GetCharacterBaseInfo(curTeamList[1])
    if CharacterBaseInfo then
      local HeadIconPath = _SP.UIManager.UIIconManager:GetCharacterCardIcon(CharacterBaseInfo.character_id)
      if HeadIconPath then
        self.IconLoader:LoadIcon(HeadIconPath, self, self.OnLoadIcon, self.WidgetBP.Img_Head)
      end
      self:SetWidgetLuaBindingValue(table.concat({"Img_Head"}), UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue(table.concat({
        "Img_Deco_1_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetCharacterSlotState(1, true)
    else
      _SP.Logger.LogFormat("c_UMG_WP_HilbertActivatorBag_V2:InitTeamInfo CharacterBaseInfo is nil character index = %s", 1)
      self:SetWidgetLuaBindingValue(table.concat({
        "Img_Head_Visibility"
      }), UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue(table.concat({
        "Img_Deco_1_Visibility"
      }), UE.ESlateVisibility.Collapsed)
      self:SetCharacterSlotState(1, false)
    end
  else
    self:SetWidgetLuaBindingValue(table.concat({
      "Img_Head_Visibility"
    }), UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue(table.concat({
      "Img_Deco_1_Visibility"
    }), UE.ESlateVisibility.Collapsed)
    self:SetCharacterSlotState(1, false)
  end
  for i = 2, #curTeamList do
    if curTeamList[i] and 0 ~= curTeamList[i] then
      local headWidget = self.WidgetBP["Avatar_" .. i]
      local CharacterBaseInfo = self.CharacterDataSystem:GetCharacterBaseInfo(curTeamList[i])
      local HeadIconPath = _SP.UIManager.UIIconManager:GetCharacterTeamHeadIcon(CharacterBaseInfo.character_id)
      if HeadIconPath then
        self.IconLoader:LoadIcon(HeadIconPath, self, self.OnLoadMaterialIcon, headWidget.Img_Head, "BaseTexture")
      end
      self:SetCharacterHeadState(i, CharacterBaseInfo)
      self:SetWidgetLuaBindingValue(table.concat({
        "Avatar_",
        i,
        "_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue(table.concat({
        "Img_Deco_",
        i,
        "_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetCharacterSlotState(i, true)
    else
      self:SetWidgetLuaBindingValue(table.concat({
        "Avatar_",
        i,
        "_Visibility"
      }), UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue(table.concat({
        "Img_Deco_",
        i,
        "_Visibility"
      }), UE.ESlateVisibility.Collapsed)
      self:SetCharacterSlotState(i, false)
    end
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:SetCharacterHeadState(characterIndex, characterBaseInfo)
  self:SetWidgetLuaBindingValue(table.concat({
    "Avatar_",
    characterIndex,
    "_Overlay_Main_Visibility"
  }), 1 == characterIndex and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue(table.concat({
    "Avatar_",
    characterIndex,
    "_Panel_Dot_Visibility"
  }), UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue(table.concat({
    "Avatar_",
    characterIndex,
    "_UMG_WP_HilbertInputHint_Visibility"
  }, UE.ESlateVisibility.Collapsed))
  local CostInfo = self.UISystem:GetCharacterActivatorCostByIndex(characterIndex)
  if CostInfo then
    self:SetWidgetLuaBindingValue(table.concat({
      "Avatar_",
      characterIndex,
      "_Text_Cost_Text"
    }), CostInfo.BaseCost + CostInfo.GemCost)
  end
  self:SetWidgetLuaBindingValue(table.concat({
    "Avatar_",
    characterIndex,
    "_Panel_Cost_Visibility"
  }), 1 == characterIndex and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  local Quality = 0
  if characterBaseInfo.Rare_Type ~= _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
    Quality = 1
  end
  self:SetWidgetLuaBindingValue(table.concat({
    "Avatar_",
    characterIndex,
    "_WidgetSwitcher_Quality_ActiveWidgetIndex"
  }), Quality)
end

function c_UMG_WP_HilbertActivatorBag_V2:SetCharacterSlotState(characterIndex, bShow)
  local curCharacterSlotLimit = self.UISystem.GemLimit[characterIndex]
  if bShow then
    for slot = 1, 3 do
      self:SetWidgetLuaBindingValue(table.concat({
        "Slot_",
        characterIndex,
        "_",
        slot,
        "_Sw_Bg_ActiveWidgetIndex"
      }), 1 == characterIndex and 0 or 1)
      if slot <= curCharacterSlotLimit then
        self:SetWidgetLuaBindingValue(table.concat({
          "Slot_",
          characterIndex,
          "_",
          slot,
          "_Visibility"
        }), UE.ESlateVisibility.SelfHitTestInvisible)
        if self.UISystem.curTeamCharacterIndex == characterIndex and self.UISystem.curTeamGemSlot == slot then
          self:SetWidgetLuaBindingValue(table.concat({
            "Slot_",
            characterIndex,
            "_",
            slot,
            "_Img_Selected_Visibility"
          }), UE.ESlateVisibility.SelfHitTestInvisible)
        else
          self:SetWidgetLuaBindingValue(table.concat({
            "Slot_",
            characterIndex,
            "_",
            slot,
            "_Img_Selected_Visibility"
          }), UE.ESlateVisibility.Collapsed)
        end
        self:SetWidgetLuaBindingValue(table.concat({
          "Slot_",
          characterIndex,
          "_",
          slot,
          "_Image_Mask_Visibility"
        }), UE.ESlateVisibility.Collapsed)
        self:SetWidgetLuaBindingValue(table.concat({
          "Slot_",
          characterIndex,
          "_",
          slot,
          "_Cp_Close_Visibility"
        }), UE.ESlateVisibility.Collapsed)
        self:SetWidgetLuaBindingValue(table.concat({
          "Slot_",
          characterIndex,
          "_",
          slot,
          "_VXCanGet_Visibility"
        }), UE.ESlateVisibility.Collapsed)
        self:SetWidgetLuaBindingValue(table.concat({
          "Slot_",
          characterIndex,
          "_",
          slot,
          "_VXGet_Visibility"
        }), UE.ESlateVisibility.Collapsed)
        local curSlotGemID = self.UISystem:GetCharacterSlotGemID(characterIndex, slot)
        if 0 ~= curSlotGemID then
          self:SetWidgetLuaBindingValue(table.concat({
            "Slot_",
            characterIndex,
            "_",
            slot,
            "_Img_Activator_Visibility"
          }), UE.ESlateVisibility.SelfHitTestInvisible)
          local curGemInfo = self.UISystem:GetGemInfoByID(curSlotGemID)
          local curSlotWidget = self.WidgetBP[table.concat({
            "Slot_",
            characterIndex,
            "_",
            slot
          })]
          self.IconLoader:LoadIcon(curGemInfo.GemIcon, self, self.OnLoadIcon, curSlotWidget.Img_Activator)
          if self.UISystem:CheckNeedGetAnimSlot(characterIndex, slot) then
            self:SetWidgetLuaBindingValue(table.concat({
              "Slot_",
              characterIndex,
              "_",
              slot,
              "_VXGet_Visibility"
            }), UE.ESlateVisibility.SelfHitTestInvisible)
            curSlotWidget:PlayAnimation(curSlotWidget.Get_In)
          end
        else
          self:SetWidgetLuaBindingValue(table.concat({
            "Slot_",
            characterIndex,
            "_",
            slot,
            "_Img_Activator_Visibility"
          }), UE.ESlateVisibility.Collapsed)
        end
      else
        self:SetWidgetLuaBindingValue(table.concat({
          "Slot_",
          characterIndex,
          "_",
          slot,
          "_Visibility"
        }), UE.ESlateVisibility.Collapsed)
      end
    end
  else
    for slot = 1, 3 do
      self:SetWidgetLuaBindingValue(table.concat({
        "Slot_",
        characterIndex,
        "_",
        slot,
        "_Visibility"
      }), UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:InitBagInfo()
  local curSlotNum = #self.UISystem.BagIndex2GemID
  curSlotNum = curSlotNum <= 30 and 30 or ((curSlotNum - 1) // 6 + 1) * 6
  self.WidgetBP.Unifall_Activator:BP_SetListItems(curSlotNum)
  self.WidgetBP.Unifall_Activator:BP_SetSelectedItem(self.UISystem.curBagGemIndex)
end

function c_UMG_WP_HilbertActivatorBag_V2:RefreshActivatorCard()
  local bSelectTop = 0 ~= self.UISystem.curTeamCharacterIndex and 0 ~= self.UISystem.curTeamGemSlot
  local bSelectBottom = 0 ~= self.UISystem.curBagGemIndex
  local TopGemID = bSelectTop and self.UISystem:GetCurCharacterSlotGemID() or 0
  local BottomGemID = bSelectBottom and self.UISystem:GetCurBagGemID() or 0
  local ButtonType = {
    None = 0,
    Embed = 1,
    Remove = 2,
    Eeplace = 3
  }
  local bInBag = 1 == self.UISystem.BagType
  if bSelectTop and bSelectBottom then
    if 0 ~= TopGemID then
      local TopGamData = {
        GemID = TopGemID,
        ButtonType = ButtonType.None,
        InBag = true
      }
      if bInBag then
        TopGamData.ButtonType = ButtonType.Remove
      end
      self.AC_TopController:SetGemData(TopGamData)
      self.AC_TopController:BindButtonClickEvent(self.UISystem, self.UISystem.DeleteCharacterSlotGem)
      local BottomGamData = {
        GemID = BottomGemID,
        ButtonType = ButtonType.None,
        InBag = true
      }
      if bInBag then
        BottomGamData.ButtonType = ButtonType.Eeplace
      end
      self.AC_BottomController:SetGemData(BottomGamData)
      self.AC_BottomController:BindButtonClickEvent(self.UISystem, self.UISystem.AddCharacterSlotGem)
    else
      local BottomGamData = {
        GemID = BottomGemID,
        ButtonType = ButtonType.None,
        InBag = true
      }
      if bInBag then
        BottomGamData.ButtonType = ButtonType.Embed
      end
      self.AC_BottomController:SetGemData(BottomGamData)
      self.AC_BottomController:BindButtonClickEvent(self.UISystem, self.UISystem.AddCharacterSlotGem)
    end
  elseif bSelectTop then
    if 0 ~= TopGemID then
      local TopGamData = {
        GemID = TopGemID,
        ButtonType = ButtonType.None,
        InBag = true
      }
      if bInBag then
        TopGamData.ButtonType = ButtonType.Remove
      end
      self.AC_TopController:SetGemData(TopGamData)
      self.AC_TopController:BindButtonClickEvent(self.UISystem, self.UISystem.DeleteCharacterSlotGem)
    else
    end
  else
    if bSelectBottom and 0 ~= BottomGemID then
      local BottomGamData = {
        GemID = BottomGemID,
        ButtonType = ButtonType.None,
        InBag = true
      }
      if bInBag then
      end
      self.AC_BottomController:SetGemData(BottomGamData)
      self.AC_BottomController:UnBindButtonClickEvent()
    else
    end
  end
  if bSelectTop and 0 ~= TopGemID then
    if not self.ActivatorCardTopIsShow then
      self:SetWidgetLuaBindingValue("ActivatorCard_Top_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self.AC_TopController:PlayAnimation("Preview_In")
      self.ActivatorCardTopIsShow = true
    end
  elseif self.ActivatorCardTopIsShow then
    self:SetWidgetLuaBindingValue("ActivatorCard_Top_Visibility", UE.ESlateVisibility.Collapsed)
    self.ActivatorCardTopIsShow = false
  end
  if bSelectBottom and 0 ~= BottomGemID then
    if not self.ActivatorCardBottomIsShow then
      self:SetWidgetLuaBindingValue("ActivatorCard_Bottom_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self.AC_BottomController:PlayAnimation("Preview_In")
      self.ActivatorCardBottomIsShow = true
    end
  elseif self.ActivatorCardBottomIsShow then
    self:SetWidgetLuaBindingValue("ActivatorCard_Bottom_Visibility", UE.ESlateVisibility.Collapsed)
    self.ActivatorCardBottomIsShow = false
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:OnActivatorListInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    if self.UISystem.curBagGemIndex == Index and self.FocusBag then
      Widget.Img_Selected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Img_Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    Widget.Image_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
    if not self.UISystem:GetBagGemID(Index) then
      Widget.Img_Activator:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      Widget.Img_Activator:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local curGemData = self.UISystem:GetGemDataByBagIndex(Index)
      local curGemInfo = self.UISystem:GetGemInfoByID(curGemData.gem_id)
      self.IconLoader:LoadIcon(curGemInfo.GemIcon, self, self.OnListLoadIcon, self.WidgetBP.Unifall_Activator, Index, "Img_Activator")
    end
    if self.btnActivatorListBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnActivatorListBinds[Index].Clicked)
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnActivatorListBinds[Index].Pressed)
    end
    self.btnActivatorListBinds[Index] = {}
    self.btnActivatorListBinds[Index].Clicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickedActivatorList, Index)
    self.btnActivatorListBinds[Index].Pressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnPressed, self, self.OnPressedActivatorList, Index)
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:OnActivatorListReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.btnActivatorListBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnActivatorListBinds[Index].Clicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnActivatorListBinds[Index].Pressed)
    self.btnActivatorListBinds[Index] = nil
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:OnClickedActivatorList(DelegateID, Index)
  _SP.Logger.LogFormat("c_UMG_WP_HilbertActivatorBag_V2:OnClickedActivatorList Index:%s", Index)
  local preGemIndex, curGemIndex = self.UISystem:SelectBagIndex(Index)
  if 0 ~= preGemIndex then
    self:SetActivatorListSelectedState(preGemIndex, false)
  end
  if 0 ~= curGemIndex then
    self:SetActivatorListSelectedState(curGemIndex, true)
    self.WidgetBP.Unifall_Activator:BP_ScrollItemIntoView(curGemIndex - 1)
  end
  if 2 == self.UISystem.BagType then
    local preCharacterIndex, preSlot, curCharacterIndex, curGemSlot = self.UISystem:SelectCharacterSlot(0, 0)
    if 0 ~= preCharacterIndex and 0 ~= preSlot then
      self:SetCharacterSlotSelectedState(preCharacterIndex, preSlot, false)
    end
  end
  self:RefreshActivatorCard()
end

function c_UMG_WP_HilbertActivatorBag_V2:OnPressedActivatorList(DelegateID, Index)
  _SP.Logger.LogFormat("c_UMG_WP_HilbertActivatorBag_V2:OnPressedActivatorList Index:%s", Index)
  if 1 ~= self.UISystem.BagType then
    return
  end
  local ChildWidget = self.WidgetBP.Unifall_Activator:GetEntryWidgetFromItem(Index - 1)
  if ChildWidget then
    local curGemID = self.UISystem:GetBagGemID(Index)
    if 0 ~= curGemID then
      local curGemInfo = self.UISystem:GetGemInfoByID(curGemID)
      if not curGemInfo then
        return
      end
      self:OnPressedDragWidget(curGemInfo.GemIcon, UE.EDragDirection.X)
      self.UISystem:DragFromGemList(curGemID)
    end
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:SetActivatorListSelectedState(gemIndex, bSelected)
  local Widget = self.WidgetBP.Unifall_Activator:GetEntryWidgetFromItem(gemIndex - 1)
  if Widget then
    Widget.Img_Selected:SetVisibility(bSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:SetCharacterSlotSelectedState(characterIndex, slot, bSelected)
  local Widget = self.WidgetBP[table.concat({
    "Slot_",
    characterIndex,
    "_",
    slot
  })]
  if Widget then
    self:SetWidgetLuaBindingValue(table.concat({
      "Slot_",
      characterIndex,
      "_",
      slot,
      "_Img_Selected_Visibility"
    }), bSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:OnClickedCharacterSlot(characterIndex, slotIndex)
  _SP.Logger.LogFormat("c_UMG_WP_HilbertActivatorBag_V2:OnClickedCharacterSlot characterIndex:%s, slotIndex:%s", characterIndex, slotIndex)
  local preCharacterIndex, preSlot, curCharacterIndex, curGemSlot = self.UISystem:SelectCharacterSlot(characterIndex, slotIndex)
  if 0 ~= preCharacterIndex and 0 ~= preSlot then
    self:SetCharacterSlotSelectedState(preCharacterIndex, preSlot, false)
  end
  if 0 ~= curCharacterIndex and 0 ~= curGemSlot then
    self:SetCharacterSlotSelectedState(curCharacterIndex, curGemSlot, true)
  end
  if 2 == self.UISystem.BagType then
    local preGemIndex, curGemIndex = self.UISystem:SelectBagIndex(0)
    if 0 ~= preGemIndex then
      self:SetActivatorListSelectedState(preGemIndex, false)
    end
  end
  if 2 == self.UISystem.CurInputDeviceType then
    self.UISystem:ClearBagGemSelected()
  end
  self:RefreshActivatorCard()
end

function c_UMG_WP_HilbertActivatorBag_V2:OnPressedCharacterSlot(characterIndex, slotIndex)
  _SP.Logger.LogFormat("c_UMG_WP_HilbertActivatorBag_V2:OnPressedCharacterSlot characterIndex:%s, slotIndex:%s", characterIndex, slotIndex)
  if 1 ~= self.UISystem.BagType then
    return
  end
  local Widget = self.WidgetBP[table.concat({
    "Slot_",
    characterIndex,
    "_",
    slotIndex
  })]
  if Widget then
    local curGemID = self.UISystem:GetCharacterSlotGemID(characterIndex, slotIndex)
    if 0 ~= curGemID then
      local curGemInfo = self.UISystem:GetGemInfoByID(curGemID)
      self:OnPressedDragWidget(curGemInfo.GemIcon, UE.EDragDirection.All)
      self.UISystem:DragFromCharacterList(curGemID, characterIndex, slotIndex)
    end
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:OnHoveredCharacterSlot(characterIndex, slotIndex)
  _SP.Logger.LogFormat("c_UMG_WP_HilbertActivatorBag_V2:OnHoveredCharacterSlot characterIndex:%s, slotIndex:%s", characterIndex, slotIndex)
  if 1 ~= self.UISystem.BagType then
    return
  end
  local Widget = self.WidgetBP[table.concat({
    "Slot_",
    characterIndex,
    "_",
    slotIndex
  })]
  if Widget and self.UISystem:IsInDragMode() then
    self.UISystem:DragToCharacterList(characterIndex, slotIndex)
    self:SetWidgetLuaBindingValue(table.concat({
      "Slot_",
      characterIndex,
      "_",
      slotIndex,
      "_VXCanGet_Visibility"
    }), UE.ESlateVisibility.SelfHitTestInvisible)
    Widget:PlayAnimation(Widget.CanGet_In)
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:OnUnhoveredCharacterSlot(characterIndex, slotIndex)
  _SP.Logger.LogFormat("c_UMG_WP_HilbertActivatorBag_V2:OnUnHoveredCharacterSlot characterIndex:%s, slotIndex:%s", characterIndex, slotIndex)
  if 1 ~= self.UISystem.BagType then
    return
  end
  local Widget = self.WidgetBP[table.concat({
    "Slot_",
    characterIndex,
    "_",
    slotIndex
  })]
  if Widget and self.UISystem:IsInDragMode() then
    self.UISystem:ClearDragTo()
    self:SetWidgetLuaBindingValue(table.concat({
      "Slot_",
      characterIndex,
      "_",
      slotIndex,
      "_VXCanGet_Visibility"
    }), UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:BindEvent_AutoSet_Btn_Btn_ClickArea_OnClicked()
  _SP.Logger.LogFormat("c_UMG_WP_HilbertActivatorBag_V2:BindEvent_AutoSet_Btn_Btn_ClickArea_OnClicked!!!")
  self.UISystem:SetGemAutoEquip(not self.IsNotAutoSetState)
end

function c_UMG_WP_HilbertActivatorBag_V2:BindEvent_AutoSet_Btn_UMG_Common_CheckBox_ButtonClickedEvent()
  _SP.Logger.LogFormat("c_UMG_WP_HilbertActivatorBag_V2:BindEvent_AutoSet_Btn_UMG_Common_CheckBox_ButtonClickedEvent!!!")
  self.UISystem:SetGemAutoEquip(not self.IsNotAutoSetState)
end

function c_UMG_WP_HilbertActivatorBag_V2:BindEvent_UMG_Common_Top_UMG_Common_Close_Btn_Close_Btn_OnClicked()
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_WP_HilbertActivatorBag_V2:BindEvent_Btn_Close_Bg_OnClicked()
  self.UISystem:ClearActivatorCard()
end

function c_UMG_WP_HilbertActivatorBag_V2:OnRefreshGemData()
  self:InitTeamInfo()
  self:InitBagInfo()
  self:RefreshActivatorCard()
end

function c_UMG_WP_HilbertActivatorBag_V2:OnClearSelected(clearSlot)
  if clearSlot then
    if 0 ~= self.UISystem.curTeamCharacterIndex and 0 ~= self.UISystem.curTeamGemSlot then
      self:SetCharacterSlotSelectedState(self.UISystem.curTeamCharacterIndex, self.UISystem.curTeamGemSlot, false)
      self.UISystem.curTeamCharacterIndex = 0
      self.UISystem.curTeamGemSlot = 0
    end
    self.FocusBag = false
    self:SetBagFocusState(false)
  end
  if 0 ~= self.UISystem.curBagGemIndex then
    self:SetActivatorListSelectedState(self.UISystem.curBagGemIndex, false)
    self.UISystem.curBagGemIndex = 0
  end
  self:RefreshActivatorCard()
end

function c_UMG_WP_HilbertActivatorBag_V2:RefreshGemAutoState()
  self.IsNotAutoSetState = self.UISystem:GetGemAutoEquip()
  self.WidgetBP.AutoSet_Btn.UMG_Common_CheckBox:WBPSetActive(not self.IsNotAutoSetState)
end

function c_UMG_WP_HilbertActivatorBag_V2:OnRefreshGemAutoState(bNotAuto)
  if self.IsNotAutoSetState == bNotAuto then
    return
  end
  self.WidgetBP.AutoSet_Btn.UMG_Common_CheckBox:WBPSetActive(not bNotAuto)
  self.IsNotAutoSetState = bNotAuto
end

function c_UMG_WP_HilbertActivatorBag_V2:BindEvent_Btn_ChangeFocus_OnClicked()
  if 2 ~= self.UISystem.CurInputDeviceType then
    return
  end
  self.FocusBag = not self.FocusBag
  self:SetBagFocusState(self.FocusBag)
end

function c_UMG_WP_HilbertActivatorBag_V2:SetBagFocusState(bFocus)
  local curTeamCharacterIndex = self.UISystem.curTeamCharacterIndex
  local curTeamGemSlot = self.UISystem.curTeamGemSlot
  local curTeamList = self.CharacterDataSystem:GetCurrentTeamList()
  if not curTeamList or 0 == _SP.SPUtil.CountTableNum(curTeamList) then
    _SP.Logger.LogFormat(string.format("c_UMG_WP_HilbertActivatorBag_V2:SetBagFocusState GetCurTeamList curTeamList is nil"))
    return
  end
  if curTeamList[1] and 0 ~= curTeamList[1] then
    local curCharacterSlotLimit = self.UISystem.GemLimit[1]
    for slot = 1, curCharacterSlotLimit do
      if 1 ~= curTeamCharacterIndex or curTeamGemSlot ~= slot then
        self.WidgetBP[table.concat({
          "Slot_",
          1,
          "_",
          slot
        })]:SetRenderOpacity(bFocus and 0.5 or 1)
      end
    end
  end
  for i = 2, #curTeamList do
    if curTeamList[i] and 0 ~= curTeamList[i] then
      local curCharacterSlotLimit = self.UISystem.GemLimit[i]
      for slot = 1, curCharacterSlotLimit do
        if curTeamCharacterIndex ~= i or curTeamGemSlot ~= slot then
          self.WidgetBP[table.concat({
            "Slot_",
            i,
            "_",
            slot
          })]:SetRenderOpacity(bFocus and 0.5 or 1)
        end
      end
    end
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_WP_HilbertActivatorBag_V2:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget then
    return
  end
  local headImageM = ImgWidget:GetDynamicMaterial()
  headImageM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_WP_HilbertActivatorBag_V2:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_WP_HilbertActivatorBag_V2:OnShowCurrencyWidget()
  local UMG_Common_CurrencyList = self.PopupModule:OnGetCurrencyWidgetByTag(self.WidgetName)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.UMG_Common_Top.Overlay_CurrencyList, self.WidgetBP, self.ControllerID, UMG_Common_CurrencyList.WidgetBP, UMG_Common_CurrencyList.ControllerID)
  self.PopupModule:GetViewModel():OpenWidget("UMG_Common_CurrencyList")
  UMG_Common_CurrencyList:OnShowRuleBtn("WPGem")
  UMG_Common_CurrencyList.WidgetBP.SizeBox_ListCurrency:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_WP_HilbertActivatorBag_V2:CreateCurrencyWidget()
  if self.PopupModule then
    self.PopupModule:OnCreateCurrencyWidget(self.WidgetName)
    self.CurrencyCreateHandle = self.PopupModule:RegisterOnCurrencyCreateFinished(self, self.OnShowCurrencyWidget)
  else
    _SP.Logger.LogError("c_UMG_WP_HilbertActivatorBag_V2:OnShow popup is nil")
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:ClearCurrencyWidget()
  if self.PopupModule and self.CurrencyCreateHandle then
    self.PopupModule:UnRegisterOnCurrencyCreateFinished(self.CurrencyCreateHandle)
    self.CurrencyCreateHandle = nil
    self.PopupModule:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:RefreshCanDragInSlot()
  if 2 == self.UISystem.CurInputDeviceType then
    return
  end
  local CanDragInSlotTable = self.UISystem:GetCanDragInSlotTable()
  for i = 1, 4 do
    if not CanDragInSlotTable[i] then
      CanDragInSlotTable[i] = {}
    end
    for j = 1, 3 do
      local gemWidget = self.WidgetBP[table.concat({
        "Slot_",
        i,
        "_",
        j
      })]
      if gemWidget then
        if CanDragInSlotTable[i][j] and true == CanDragInSlotTable[i][j] then
          self:SetWidgetLuaBindingValue(table.concat({
            "Slot_",
            i,
            "_",
            j,
            "_Img_Drag_Visibility"
          }), UE.ESlateVisibility.SelfHitTestInvisible)
        else
          self:SetWidgetLuaBindingValue(table.concat({
            "Slot_",
            i,
            "_",
            j,
            "_Img_Drag_Visibility"
          }), UE.ESlateVisibility.Collapsed)
        end
      end
    end
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:OnPressedDragWidget(GemIconPath, DragDirection)
  if 2 == self.UISystem.CurInputDeviceType then
    return
  end
  local DragWidget = self.WidgetBP.DragRegion:GetDragInWidget()
  if not DragWidget then
    return
  end
  DragWidget.Sw_Bg:SetVisibility(UE.ESlateVisibility.Collapsed)
  DragWidget.Img_Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
  DragWidget.Btn_ClickArea:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Unifall_Activator:SetIsPointerScrollingEnabled(false)
  self.IconLoader:LoadIcon(GemIconPath, self, self.OnLoadIcon, DragWidget.Img_Activator)
  self.WidgetBP.DragRegion:SetDragDirection(DragDirection)
  self.WidgetBP.DragRegion:StartJudgeDrag()
end

function c_UMG_WP_HilbertActivatorBag_V2:OnDragStart()
  if 2 == self.UISystem.CurInputDeviceType then
    return
  end
  _SP.Logger.LogFormat("c_UMG_WP_HilbertActivatorBag_V2:OnDragStart !!!")
  self:SetDragHoverVisi(true)
  self.UISystem:SetDragIcon(false)
  self.UISystem:SetInDragMode(true)
  self.UISystem:CheckCanDragInSlot()
end

function c_UMG_WP_HilbertActivatorBag_V2:OnDragEnd()
  if 2 == self.UISystem.CurInputDeviceType then
    return
  end
  _SP.Logger.LogFormat("c_UMG_WP_HilbertActivatorBag_V2:OnDragEnd !!!")
  self.WidgetBP.Unifall_Activator:SetIsPointerScrollingEnabled(true)
  self:SetDragHoverVisi(false)
  self.UISystem:DragInGem()
  self.UISystem:SetInDragMode(false)
  self.UISystem:ClearCanDragInSlot()
end

function c_UMG_WP_HilbertActivatorBag_V2:OnDragJudgeFail()
  if 2 == self.UISystem.CurInputDeviceType then
    return
  end
  _SP.Logger.LogFormat("c_UMG_WP_HilbertActivatorBag_V2:OnDragJudgeFail !!!")
  self.WidgetBP.Unifall_Activator:SetIsPointerScrollingEnabled(true)
end

function c_UMG_WP_HilbertActivatorBag_V2:SetDragFromIconInCharacterSlot(bShow, characterIndex, slot)
  if 2 == self.UISystem.CurInputDeviceType then
    return
  end
  local Widget = self.WidgetBP[table.concat({
    "Slot_",
    characterIndex,
    "_",
    slot
  })]
  if Widget then
    if bShow then
      self:SetWidgetLuaBindingValue(table.concat({
        "Slot_",
        characterIndex,
        "_",
        slot,
        "_Image_Mask_Visibility"
      }), UE.ESlateVisibility.Collapsed)
    else
      self:SetWidgetLuaBindingValue(table.concat({
        "Slot_",
        characterIndex,
        "_",
        slot,
        "_Image_Mask_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:SetDragFromIconInBag(bShow, GemID)
  if 2 == self.UISystem.CurInputDeviceType then
    return
  end
  local isFindGem, Index = self.UISystem:GetGemInBagIndexByGemID(GemID)
  if isFindGem then
    local ChildWidget = self.WidgetBP.Unifall_Activator:GetEntryWidgetFromItem(Index - 1)
    if ChildWidget then
      if bShow then
        ChildWidget.Image_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
      else
        ChildWidget.Image_Mask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:SetDragHoverVisi(bVisible)
  if 1 ~= self.UISystem.BagType then
    return
  end
  if 2 == self.UISystem.CurInputDeviceType then
    return
  end
  self:SetWidgetLuaBindingValue("Btn_DragHover_Visibility", bVisible and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_WP_HilbertActivatorBag_V2:BindEvent_Btn_DragHover_OnHovered()
  if 1 ~= self.UISystem.BagType then
    return
  end
  if 2 == self.UISystem.CurInputDeviceType then
    return
  end
  if self.UISystem:IsInDragMode() then
    self.UISystem:DragToGemList()
    local DragFrom = self.UISystem.DragFrom
    if DragFrom then
      local Widget = self.WidgetBP[table.concat({
        "Slot_",
        DragFrom.CharacterIndex,
        "_",
        DragFrom.GemSlot
      })]
      if Widget then
        self:SetWidgetLuaBindingValue(table.concat({
          "Slot_",
          DragFrom.CharacterIndex,
          "_",
          DragFrom.GemSlot,
          "_Cp_Close_Visibility"
        }), UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
  end
end

function c_UMG_WP_HilbertActivatorBag_V2:BindEvent_Btn_DragHover_OnUnhovered()
  if 1 ~= self.UISystem.BagType then
    return
  end
  if 2 == self.UISystem.CurInputDeviceType then
    return
  end
  if self.UISystem:IsInDragMode() then
    self.UISystem:ClearDragTo()
    local DragFrom = self.UISystem.DragFrom
    if DragFrom then
      local Widget = self.WidgetBP[table.concat({
        "Slot_",
        DragFrom.CharacterIndex,
        "_",
        DragFrom.GemSlot
      })]
      if Widget then
        self:SetWidgetLuaBindingValue(table.concat({
          "Slot_",
          DragFrom.CharacterIndex,
          "_",
          DragFrom.GemSlot,
          "_Cp_Close_Visibility"
        }), UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

return c_UMG_WP_HilbertActivatorBag_V2
