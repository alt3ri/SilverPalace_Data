local c_UMG_MainElementAbnormal = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local RichTbl = {
  {
    NumStr = "<N_24_Fire>",
    TextStr = "<S_24_Fire>"
  },
  {NumStr = "<N_24_Ice>", TextStr = "<S_24_Ice>"},
  {
    NumStr = "<N_24_Thunder>",
    TextStr = "<S_24_Thunder>"
  },
  {
    NumStr = "<N_24_Gravity>",
    TextStr = "<S_24_Gravity>"
  },
  {
    NumStr = "<N_24_Radiation>",
    TextStr = "<S_24_Radiation>"
  },
  {
    NumStr = "<N_24_Corrosion>",
    TextStr = "<S_24_Corrosion>"
  },
  {
    NumStr = "<N_24_Burst>",
    TextStr = "<S_24_Burst>"
  }
}

function c_UMG_MainElementAbnormal:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_MainTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TipTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tip = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ListTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_Normal_Line_Gravity = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Normal_Gravity = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Active_Gravity = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_HighLevel_Gravity = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Color_Gravity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Normal_Line_Corrosion = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Normal_Corrosion = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Active_Corrosion = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_HighLevel_Corrosion = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Color_Corrosion = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Normal_Line_Fire = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Normal_Fire = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Active_Fire = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_HighLevel_Fire = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Color_Fire = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Normal_Line_Radiation = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Normal_Radiation = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Active_Radiation = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_HighLevel_Radiation = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Color_Radiation = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Normal_Line_Thunder = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Normal_Thunder = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Active_Thunder = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_HighLevel_Thunder = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Color_Thunder = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Normal_Line_Ice = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Normal_Ice = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Active_Ice = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_HighLevel_Ice = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Color_Ice = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Normal_Line_Burst = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Normal_Burst = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Active_Burst = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_HighLevel_Burst = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Color_Burst = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Normal_Silver = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Active_Silver = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_HighLevel_Silver = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Color_Silver = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Level_Silver = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Level_Gravity = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Corrosion = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Fire = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Radiation = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Thunder = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Ice = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Burst = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_Normal_Buttom_Gravity = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Normal_Buttom_Corrosion = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Normal_Buttom_Fire = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Normal_Buttom_Radiation = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Normal_Buttom_Thunder = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Normal_Buttom_Ice = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Normal_Buttom_Burst = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_SliverLight_Gravity = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_SliverLight_Corrosion = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_SliverLight_Fire = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_SliverLight_Radiation = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_SliverLight_Thunder = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_SliverLight_Ice = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_SliverLight_Burst = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_SliverLight_Sliver = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetWidgetLuaBindingLocalizedText("Text_MainTitle", 1700001001)
  self:SetWidgetLuaBindingLocalizedText("Text_TipTitle", 1700001001)
  self:SetWidgetLuaBindingLocalizedText("Text_Tip", 1700001003)
  self:SetWidgetLuaBindingLocalizedText("Text_ListTitle", 1700001002)
  local CommonTopController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top_64)
  if CommonTopController then
    CommonTopController:SetCommonTitle(nil, nil, 1700001001)
    CommonTopController:BindCloseBtnClick(self, self.Btn_Close_Clicked)
  end
  self.IconLoad = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.EntryBtnBind = {}
  self.UniFallViewListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Element_Entry.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.UniFallViewReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Element_Entry.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.UISystem = self.ParentSubModule.SubSystems.ElementAbnormalUI
  self.IsUseNavigation = false
  self.OperationController = nil
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_MainElementAbnormal:OnUnInitialize()
  if self.IconLoad then
    self.IconLoad:UnInitializeIconLoader()
    self.IconLoad = nil
  end
  for k, v in pairs(self.EntryBtnBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnUnhovered)
  end
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewListHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewReleaseHandle)
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
end

function c_UMG_MainElementAbnormal:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    self.IsUseNavigation = true
  elseif 1 == InputDeviceType then
    self.IsUseNavigation = false
  end
  if not self.IsUseNavigation then
    local Num = self.WidgetBP.Element_Entry:GetListItems()
    for i = 1, Num do
      local Widget = self.WidgetBP.Element_Entry:GetEntryWidgetFromItem(i - 1)
      if Widget then
        Widget.Oly_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

function c_UMG_MainElementAbnormal:OpenSelfWidget()
  self:InitRoulette()
  self:InitList()
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_MainElementAbnormal:OnShow()
end

function c_UMG_MainElementAbnormal:OnHidden()
  self.UISystem:TryExitSystem()
end

function c_UMG_MainElementAbnormal:OnExitKeyExecute()
  self.bExitFromKey = true
  self:Btn_Close_Clicked()
  return true
end

function c_UMG_MainElementAbnormal:InitRoulette()
  local ElementMap = {
    [1] = "Fire",
    [2] = "Ice",
    [3] = "Thunder",
    [4] = "Gravity",
    [5] = "Radiation",
    [6] = "Corrosion",
    [7] = "Burst"
  }
  local LevelStrMap = {
    [0] = "I",
    [1] = "I",
    [2] = "III",
    [3] = "V",
    [4] = "V"
  }
  local ElementTable = self.UISystem:GetElementTable()
  for _, Info in pairs(ElementTable) do
    if Info.Priority > 0 then
      local ElementBaseStr = ElementMap[Info.Priority]
      local NormalVMStr = "Vis_Normal_" .. ElementBaseStr
      local ActiveVMStr = "Vis_Active_" .. ElementBaseStr
      local HighlevelVMStr = "Vis_HighLevel_" .. ElementBaseStr
      local ColorStr = "Color_" .. ElementBaseStr
      local LevelStrVM = "Text_Level_" .. ElementBaseStr
      local WidgetName = "Element_" .. ElementBaseStr
      local LineStr = "Vis_Normal_Line_" .. ElementBaseStr
      local SliverLightStr = "Vis_SliverLight_" .. ElementBaseStr
      local bSliverActive = self.UISystem:GetSliverActive()
      if Info.Active then
        self:SetWidgetLuaBindingValue(NormalVMStr, UE.ESlateVisibility.Collapsed)
        self:SetWidgetLuaBindingValue(ActiveVMStr, UE.ESlateVisibility.SelfHitTestInvisible)
        self:SetWidgetLuaBindingValue(HighlevelVMStr, UE.ESlateVisibility.SelfHitTestInvisible)
      else
        self:SetWidgetLuaBindingValue(NormalVMStr, UE.ESlateVisibility.SelfHitTestInvisible)
        self:SetWidgetLuaBindingValue(ActiveVMStr, UE.ESlateVisibility.Collapsed)
        self:SetWidgetLuaBindingValue(HighlevelVMStr, UE.ESlateVisibility.Collapsed)
      end
      self:SetWidgetLuaBindingValue(LineStr, UE.ESlateVisibility.Collapsed)
      local LevelStr = LevelStrMap[Info.Num] or "I"
      self:SetWidgetLuaBindingValue(LevelStrVM, LevelStr)
      local IconInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, Info.Priority)
      if IconInfo then
        self.IconLoad:LoadIcon(IconInfo.ElementIcon, self, self.OnLoadIcon, self.WidgetBP[WidgetName], "icon_GreyElement", "icon_ElementActivation")
        local LinearColor = _SP.UIUtil.HexToFLinearColor(IconInfo.Color .. "FF")
        self:SetWidgetLuaBindingValue(ColorStr, LinearColor)
      end
      self:SetWidgetLuaBindingValue(SliverLightStr, UE.ESlateVisibility.Collapsed)
      self.WidgetBP[WidgetName].Overlay_level:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self.WidgetBP.Element_Silver.Overlay_level:SetVisibility(UE.ESlateVisibility.Collapsed)
  local TempPath = "/Game/UI/Common/Atlas/Icon/Title/icon_title_ElementAbnormal.icon_title_ElementAbnormal"
  self.IconLoad:LoadIcon(TempPath, self, self.OnLoadIcon, self.WidgetBP.Element_Silver, "icon_GreyElement", "icon_ElementActivation")
end

function c_UMG_MainElementAbnormal:InitList()
  self.NowIndex = -1
  self.AnimDelay = 0.1
  self.ElementTable = self.UISystem:GetElementTable()
  self.WidgetBP.Element_Entry:BP_SetListItems(#self.ElementTable)
  self.WidgetBP.Element_Entry:PlayAnimationByOrder(self.AnimDelay)
end

function c_UMG_MainElementAbnormal:OnEntryInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local Info = self.ElementTable[TableIndex]
  if self.NowIndex == TableIndex and self.IsUseNavigation then
    Widget.Oly_Focus:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Oly_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if Info.Priority > 0 then
    local IconInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, Info.Priority)
    local AbnormalInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ElementAbnormalUI, Info.Priority)
    if IconInfo then
      self.IconLoad:LoadIcon(IconInfo.ElementIcon, self, self.OnLoadIconList, TableIndex)
      local LinearColor = _SP.UIUtil.HexToFLinearColor(IconInfo.Color .. "FF")
      Widget.Image_ElementIcon:SetColorAndOpacity(LinearColor)
    end
    if not Info.Active then
      local LinearColor = _SP.UIUtil.HexToFLinearColor("#242424FF")
      Widget.Image_ElementIcon:SetColorAndOpacity(LinearColor)
    end
    if Info.Active then
      Widget.TextBlock_Level:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.TextBlock_Level:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    local LevelStrMap = {
      [0] = "I",
      [1] = "I",
      [2] = "III",
      [3] = "V",
      [4] = "V"
    }
    Widget.TextBlock_Level:SetText(LevelStrMap[Info.Num])
    if AbnormalInfo then
      Widget.TextBlock_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(AbnormalInfo.Name))
      local Str = self:TransProcessing(AbnormalInfo.Desc, Info.Num, Info.Priority, Info.Active)
      Widget.Text_Content:SetText(Str)
      Widget.Text_Content_grey:SetText(Str)
    end
  else
  end
  if Info.Active then
    Widget.Image_NotActivation:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Image_Activation:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Img_Active:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Image_Normal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Image_Grey:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.SB_Content:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.SB_GreyContent:SetVisibility(UE.ESlateVisibility.Collapsed)
    local LinearColor = _SP.UIUtil.HexToFLinearColor("#FFF6CAFF")
    local SlateColor = UE.FSlateColor()
    SlateColor.SpecifiedColor = LinearColor
    Widget.TextBlock_Title:SetColorAndOpacity(SlateColor)
  else
    Widget.Image_NotActivation:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Image_Activation:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Img_Active:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Image_Normal:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Image_Grey:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.SB_Content:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.SB_GreyContent:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local LinearColor = _SP.UIUtil.HexToFLinearColor("#242424FF")
    local SlateColor = UE.FSlateColor()
    SlateColor.SpecifiedColor = LinearColor
    Widget.TextBlock_Title:SetColorAndOpacity(SlateColor)
  end
  self.EntryBtnBind[TableIndex] = {}
  self.EntryBtnBind[TableIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnEntryClicked, TableIndex)
  self.EntryBtnBind[TableIndex].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnHovered, self, self.OnEntryHovered, TableIndex)
  self.EntryBtnBind[TableIndex].OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnUnhovered, self, self.OnEntryUnhovered, TableIndex)
end

function c_UMG_MainElementAbnormal:OnEntryReleased(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  if self.EntryBtnBind[TableIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EntryBtnBind[TableIndex].OnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EntryBtnBind[TableIndex].OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EntryBtnBind[TableIndex].OnUnhovered)
    self.EntryBtnBind[TableIndex] = nil
  end
end

function c_UMG_MainElementAbnormal:OnEntryClicked(DelegateID, Index)
  if Index ~= self.NowIndex then
    self.NowIndex = Index
  end
  local Info = self.ElementTable[self.NowIndex]
  local ElementID = Info.Priority > 0 and Info.Priority or #self.ElementTable
  local AbnormalInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ElementAbnormalUI, ElementID)
  if AbnormalInfo and AbnormalInfo.Annotation then
    local Params = {}
    for k, ID in pairs(AbnormalInfo.Annotation) do
      local Temp = {}
      Temp.ID = ID
      Temp.Params = {}
      Params[#Params + 1] = Temp
    end
    _SP.SystemFunctionController:SwitchDependentGroup("AnnotationPopup", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenAnnotation", Params, false, {
      "ElementAbnormalShow"
    })
  end
end

function c_UMG_MainElementAbnormal:OnEntryHovered(DelegateID, Index)
  local OldWidget = self.WidgetBP.Element_Entry:GetEntryWidgetFromItem(self.NowIndex - 1)
  if OldWidget then
    OldWidget.Oly_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.NowIndex = Index
  local Widget = self.WidgetBP.Element_Entry:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
  if self.IsUseNavigation then
    if self:CheckNowIndexHasAnnotation() then
      Widget.RTB_GamepadTip:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.RTB_GamepadTip:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_MainElementAbnormal:OnEntryUnhovered(DelegateID, Index)
  local Widget = self.WidgetBP.Element_Entry:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
end

function c_UMG_MainElementAbnormal:CheckNowIndexHasAnnotation()
  local Info = self.ElementTable[self.NowIndex]
  local ElementID = Info.Priority > 0 and Info.Priority or #self.ElementTable
  local AbnormalInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ElementAbnormalUI, ElementID)
  if AbnormalInfo and AbnormalInfo.Annotation then
    return true
  end
  return false
end

function c_UMG_MainElementAbnormal:TransProcessing(TransID, Num, Priority, bActive)
  local OriginalStr = _SP.MultiLanguageManager:GetLanguageTransData(TransID)
  local DeactiveStr = bActive and "<N_Title24>" or "<N_Enable24>"
  local NumStrTbl = {}
  for i = 1, 3 do
    if i == Num or 3 == i and Num > 3 then
      NumStrTbl[#NumStrTbl + 1] = "<N_Green24_A>"
      NumStrTbl[#NumStrTbl + 1] = tostring(i)
      NumStrTbl[#NumStrTbl + 1] = "</>"
    else
      NumStrTbl[#NumStrTbl + 1] = DeactiveStr
      NumStrTbl[#NumStrTbl + 1] = tostring(i)
      NumStrTbl[#NumStrTbl + 1] = "</>"
    end
    if i < 3 then
      NumStrTbl[#NumStrTbl + 1] = "/"
    end
  end
  local NumStr = table.concat(NumStrTbl)
  local OriginalStr_Num = string.gsub(OriginalStr, "{0}", NumStr)
  local LevelStrTbl = {}
  local NumMap = {
    "I",
    "III",
    "V"
  }
  for i = 1, 3 do
    if i == Num or 3 == i and Num > 3 then
      LevelStrTbl[#LevelStrTbl + 1] = "<N_Green24_A>"
      LevelStrTbl[#LevelStrTbl + 1] = NumMap[i]
      LevelStrTbl[#LevelStrTbl + 1] = "</>"
    else
      NumStrTbl[#NumStrTbl + 1] = DeactiveStr
      LevelStrTbl[#LevelStrTbl + 1] = NumMap[i]
      NumStrTbl[#NumStrTbl + 1] = "</>"
    end
    if i < 3 then
      LevelStrTbl[#LevelStrTbl + 1] = "/"
    end
  end
  local LevelStr = table.concat(LevelStrTbl)
  local OriginalStr_NumLevel = string.gsub(OriginalStr_Num, "{1}", LevelStr)
  local DamageTbl = {}
  if Num >= 3 then
    local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
    local Damage = RoleManager:GetElementAbnormalDamage()
    local Params = self.UISystem:GetAttributeParams(Priority)
    DamageTbl[#DamageTbl + 1] = RichTbl[Priority].NumStr
    DamageTbl[#DamageTbl + 1] = Damage
    DamageTbl[#DamageTbl + 1] = "</>"
  else
    DamageTbl[#DamageTbl + 1] = RichTbl[Priority].TextStr
    DamageTbl[#DamageTbl + 1] = _SP.MultiLanguageManager:GetLanguageTransData(1700001020)
    DamageTbl[#DamageTbl + 1] = "</>"
  end
  local DamageStr = table.concat(DamageTbl)
  local FinalStr = string.gsub(OriginalStr_NumLevel, "{2}", DamageStr)
  return FinalStr
end

function c_UMG_MainElementAbnormal:Btn_Close_Clicked()
  self.ViewModel:CloseWidget("UMG_MainElementAbnormal")
end

function c_UMG_MainElementAbnormal:OnLoadIcon(Texture, ImgWidget, ChildA, ChildB)
  if not Texture then
    return
  end
  if ImgWidget and ChildA and ImgWidget[ChildA] then
    ImgWidget[ChildA]:SetBrushFromTexture(Texture)
  end
  if ImgWidget and ChildB and ImgWidget[ChildB] then
    ImgWidget[ChildB]:SetBrushFromTexture(Texture)
  end
end

function c_UMG_MainElementAbnormal:OnLoadIconList(Texture, Index)
  if not Texture then
    return
  end
  local Widget = self.WidgetBP.Element_Entry:GetEntryWidgetFromItem(Index - 1)
  if Widget and Widget.Image_ElementIcon then
    Widget.Image_ElementIcon:SetBrushFromTexture(Texture)
  end
end

function c_UMG_MainElementAbnormal:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
    if true == bIsTrigger then
      self:OnEntryClicked(self.NowIndex)
    end
    return true
  end
  return false
end

return c_UMG_MainElementAbnormal
