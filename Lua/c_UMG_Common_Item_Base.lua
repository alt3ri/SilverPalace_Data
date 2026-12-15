local c_UMG_Common_Item_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)
local NeedStopAnimationNameList = {"Pressed", "Select"}
local ParseNameSlotTagParamsFunctionName = {
  Slot_CornerTag = {
    TextTag = "ParseTagParams_TextTag",
    ComposeLimit = "ParseTagParams_ComposeLimit",
    TempChar = "ParseTagParams_TempChar"
  },
  Slot_State = {
    Received = "ParseTagParams_Received",
    MonthCard = "ParseTagParams_MonthCard"
  },
  Slot_Reduce = {
    Reduce = "ParseTagParams_Reduce"
  },
  Slot_BgEffect = {
    MonthCard = "ParseTagParams_MonthCard"
  },
  Slot_CornerGroup = {
    CharacterCoreEquipment = "ParseTagParams_CharacterCoreEquipment",
    CharacterIdentity = "ParseTagParams_CharacterIdentity"
  }
}

function c_UMG_Common_Item_Base:OnInitialize_Base(ItemBgType)
  self.ItemBgType = ItemBgType or _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.Delegate_ButtonClicked_Btn_Reduce = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_ButtonClicked_Btn_ClickArea = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_ButtonClicked_ShowTipsBtn = _SP.DeclarationUtil.LuaDelegate()
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  if not self.ItemTableReader then
    _SP.Logger.LogWarn("c_UMG_Common_Item_Base:OnInitialize_Base : ItemTableReader is nil")
  end
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.TagName_Slot_Empty = "None"
  self.TagName_Slot_CornerGroup = "None"
  self.TagName_Slot_State = "None"
  self.TagName_Slot_Marked = "None"
  self.TagName_Slot_CornerTag = "None"
  self.TagName_Slot_Reduce = "None"
  self.TagName_Slot_BgEffect = "None"
  self:InitView()
end

function c_UMG_Common_Item_Base:OnUnInitialize_Base()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.Delegate_ButtonClicked_Btn_Reduce then
    self.Delegate_ButtonClicked_Btn_Reduce:UnBind()
  end
  if self.Delegate_ButtonClicked_Btn_ClickArea then
    self.Delegate_ButtonClicked_Btn_ClickArea:UnBind()
  end
  if self.Delegate_ButtonClicked_ShowTipsBtn then
    self.Delegate_ButtonClicked_ShowTipsBtn:UnBind()
  end
  self:_UnRegisterReduceButtonHandle()
end

function c_UMG_Common_Item_Base:OnShow_Base()
end

function c_UMG_Common_Item_Base:OnHidden_Base()
end

function c_UMG_Common_Item_Base:InitView()
  local NameSlotFunctionNameList = {
    "SetTag_Slot_Empty",
    "SetTag_Slot_CornerGroup",
    "SetTag_Slot_State",
    "SetTag_Slot_Marked",
    "SetTag_Slot_CornerTag",
    "SetTag_Slot_Reduce",
    "SetTag_Slot_BgEffect"
  }
  for _, NameSlotFunctionName in pairs(NameSlotFunctionNameList) do
    if type(self[NameSlotFunctionName]) == "function" then
      self[NameSlotFunctionName](self, "None")
    end
  end
  self:_InitAnimationState()
  self:SetSelect(false)
  self:SetItemID(nil)
  self:SetDisable(false)
  self.WidgetBP.Btn_ClickArea:SetIsEnabled(true)
end

function c_UMG_Common_Item_Base:SetItemID(ItemID, CountText, bForceShowText)
  if not self.WidgetBP then
    return
  end
  self.ItemID = ItemID
  if not ItemID then
    self:SetWidgetLuaBindingValue("ItemContent_Visibility", UE.ESlateVisibility.Collapsed)
  else
    local ItemUIInfo = self:GetItemUIInfo(ItemID)
    if ItemUIInfo then
      self:SetIconPath(ItemUIInfo.IconPath)
      self:SetBgPath(ItemUIInfo.BgPath)
      if CountText then
        self:SetItemCountText(CountText, bForceShowText)
      end
      self:SetItemRare(ItemUIInfo.Rare)
    else
      _SP.Logger.LogWarn("c_UMG_Common_Item_Base:SetItemID : ItemData Could not find,ItemID:is %s", tostring(ItemID))
      self:SetWidgetLuaBindingValue("ItemContent_Visibility", UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Common_Item_Base:SetMotiveID(MotiveUID, CountText, bForceShowText)
  if not self.WidgetBP then
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not MotiveUID then
    self:SetWidgetLuaBindingValue("ItemContent_Visibility", UE.ESlateVisibility.Collapsed)
  else
    local MotiveData = PlayerDetailDataModule:GetMotiveData(MotiveUID)
    local ItemID = MotiveData.ItemID
    local ItemUIInfo = self:GetItemUIInfo(ItemID)
    if MotiveData then
      self:SetIconPath(MotiveData:GetMotiveIconPath())
      self:SetBgPath(ItemUIInfo.BgPath)
      if CountText then
        self:SetItemCountText(CountText, bForceShowText)
      end
      self:SetItemRare(MotiveData.Rare)
    else
      _SP.Logger.LogWarn("c_UMG_Common_Item_Base:SetMotiveID : MotiveData Could not find,MotiveUID:is %s", tostring(MotiveUID))
      self:SetWidgetLuaBindingValue("ItemContent_Visibility", UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Common_Item_Base:SetItemCountText(CountText, bForceShowText)
  if not self.WidgetBP then
    return
  end
  if self.ItemBgType == _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common then
    self:SetWidgetLuaBindingValue("ItemContent_Txt_Num_Text", CountText or "")
  elseif not CountText or 0 == tonumber(CountText) and not bForceShowText then
    self:SetWidgetLuaBindingValue("ItemContent_Overlay_Num_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("ItemContent_Overlay_Num_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("ItemContent_Txt_Num_Text", CountText)
  end
end

function c_UMG_Common_Item_Base:RegisterRedDotWidget(RedDotConfigId, DynamicId)
  if not (self.RedDotUIModule and self.WidgetBP) or not self.WidgetBP.RedDot then
    return
  end
  return self.RedDotUIModule:RegisterRedDotWidget(RedDotConfigId, self.WidgetBP.RedDot, DynamicId)
end

function c_UMG_Common_Item_Base:UnRegisterRedDotWidgetByRegisterID(RegisterId)
  if not self.RedDotUIModule then
    return
  end
  self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterId)
end

function c_UMG_Common_Item_Base:SetDisable(bDisable)
  if not self.WidgetBP then
    return
  end
  self.WidgetBP:WBPSetDisable(bDisable or false)
  if bDisable then
    self:SetWidgetLuaBindingValue("Btn_ClickArea_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Btn_ClickArea_Visibility", UE.ESlateVisibility.Visible)
  end
end

function c_UMG_Common_Item_Base:SetSelect(bSelect)
  if not self.WidgetBP then
    return
  end
  self.WidgetBP:WBPSetSelect(bSelect or false)
end

function c_UMG_Common_Item_Base:GetNameSlotActiveWidget(NameSlotWidgetName)
  if not self.WidgetBP then
    return
  end
  if not self.WidgetBP[NameSlotWidgetName] or not self.WidgetBP[NameSlotWidgetName].GetActiveChildWidget then
    _SP.Logger.LogWarn("c_UMG_Common_Item_Base:GetNameSlotActiveWidget() - Could not find NameSlotWidgetName %s", tostring(NameSlotWidgetName))
    return
  end
  return self.WidgetBP[NameSlotWidgetName]:GetActiveChildWidget()
end

function c_UMG_Common_Item_Base:SetIconPath(ImagePath)
  self.IconLoader:LoadIcon(ImagePath, self, self._OnIconImageLoadedFinish)
end

function c_UMG_Common_Item_Base:SetBgPath(ImagePath)
  self.IconLoader:LoadIcon(ImagePath, self, self._OnBgImageLoadedFinished)
end

function c_UMG_Common_Item_Base:SetTag_Slot_Empty(TagName, ...)
  local Ret, ActiveWidget = self:_SetSPNameSlotTagName("Slot_Empty", TagName, ...)
  return ActiveWidget
end

function c_UMG_Common_Item_Base:SetTag_Slot_CornerGroup(TagName, ...)
  local Ret, ActiveWidget = self:_SetSPNameSlotTagName("Slot_CornerGroup", TagName, ...)
  return ActiveWidget
end

function c_UMG_Common_Item_Base:SetTag_Slot_State(TagName, ...)
  local Ret, ActiveWidget = self:_SetSPNameSlotTagName("Slot_State", TagName, ...)
  return ActiveWidget
end

function c_UMG_Common_Item_Base:SetTag_Slot_Marked(TagName, ...)
  local Ret, ActiveWidget = self:_SetSPNameSlotTagName("Slot_Marked", TagName, ...)
  if Ret then
    self:_UpdateFrame_MarkedVisibility()
  end
  return ActiveWidget
end

function c_UMG_Common_Item_Base:SetTag_Slot_CornerTag(TagName, ...)
  local Ret, ActiveWidget = self:_SetSPNameSlotTagName("Slot_CornerTag", TagName, ...)
  return ActiveWidget
end

function c_UMG_Common_Item_Base:SetTag_Slot_Reduce(TagName, ...)
  local Ret, ActiveWidget = self:_SetSPNameSlotTagName("Slot_Reduce", TagName, ...)
  if Ret then
    self:_UpdateFrame_MarkedVisibility()
    if self.TagName_Slot_Reduce ~= "Reduce" then
      self:_UnRegisterReduceButtonHandle()
    end
  end
  return ActiveWidget
end

function c_UMG_Common_Item_Base:SetTag_Slot_BgEffect(TagName, ...)
  local Ret, ActiveWidget = self:_SetSPNameSlotTagName("Slot_BgEffect", TagName, ...)
  return ActiveWidget
end

function c_UMG_Common_Item_Base:BindClickedEvent_Btn_ClickArea(LuaObject, CallBackFunc, ...)
  self.Delegate_ButtonClicked_Btn_ClickArea:Bind(LuaObject, CallBackFunc, ...)
end

function c_UMG_Common_Item_Base:BindClickedEvent_Btn_Reduce(LuaObject, CallBackFunc, ...)
  self.Delegate_ButtonClicked_Btn_Reduce:Bind(LuaObject, CallBackFunc, ...)
end

function c_UMG_Common_Item_Base:BindClickedEvent_ShowTipsBtn(LuaObject, CallBackFunc, ...)
  self.Delegate_ButtonClicked_ShowTipsBtn:Bind(LuaObject, CallBackFunc, ...)
end

function c_UMG_Common_Item_Base:UnBindClickedEvent_Btn_ClickArea()
  self.Delegate_ButtonClicked_Btn_ClickArea:UnBind()
end

function c_UMG_Common_Item_Base:UnBindClickedEvent_Btn_Reduce()
  self.Delegate_ButtonClicked_Btn_Reduce:UnBind()
end

function c_UMG_Common_Item_Base:UnBindClickedEvent_ShowTipsBtn()
  self.Delegate_ButtonClicked_ShowTipsBtn:UnBind()
end

function c_UMG_Common_Item_Base:_OnIconImageLoadedFinish(Image)
  if not Image then
    return
  end
  self:SetWidgetLuaBindingValue("ItemContent_Img_Item_SetBrushFromTexture", Image)
  self:SetWidgetLuaBindingValue("ItemContent_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Common_Item_Base:_OnBgImageLoadedFinished(Image)
  if not Image then
    return
  end
  self:SetWidgetLuaBindingValue("ItemContent_Img_Bg_Quality_SetBrushFromTexture", Image)
  self:SetWidgetLuaBindingValue("ItemContent_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Common_Item_Base:_OnLoadedFinished(Image, ImageWidget)
  if not Image or not ImageWidget then
    return
  end
  ImageWidget:SetBrushFromTexture(Image)
end

function c_UMG_Common_Item_Base:_SetSPNameSlotTagName(NameSlotWidgetName, TagName, ...)
  if not self.WidgetBP then
    return false
  end
  if not self.WidgetBP[NameSlotWidgetName] or not self.WidgetBP[NameSlotWidgetName].SetActiveByTag then
    return false
  end
  TagName = TagName or "None"
  if "None" == TagName then
    self.WidgetBP[NameSlotWidgetName]:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self.WidgetBP[NameSlotWidgetName]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.WidgetBP[NameSlotWidgetName]:SetActiveByTag(TagName)
  local Widget = self.WidgetBP[NameSlotWidgetName]:GetActiveChildWidget()
  if Widget then
    local NameSlotFunctionMap = ParseNameSlotTagParamsFunctionName[NameSlotWidgetName]
    if NameSlotFunctionMap and NameSlotFunctionMap[TagName] and type(self[NameSlotFunctionMap[TagName]]) == "function" then
      self[NameSlotFunctionMap[TagName]](self, Widget, ...)
    end
    self["TagName_" .. NameSlotWidgetName] = TagName
  elseif "None" ~= TagName then
    _SP.Logger.LogWarn("c_UMG_Common_Item_Base:_SetSPNameSlotTagName() - Could not find Active Child Widget for NameSlotWidgetName %s,TagName %s", tostring(NameSlotWidgetName), tostring(TagName))
  else
    self["TagName_" .. NameSlotWidgetName] = TagName
  end
  return true, Widget
end

function c_UMG_Common_Item_Base:GetItemUIInfo(ItemID)
  if not self.ItemTableReader then
    return
  end
  local ItemData = self.ItemTableReader:GetItemInfoById(ItemID)
  if not ItemData then
    return
  end
  local ItemBgPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(self.ItemBgType, ItemData.Rare)
  local ItemUIInfo = {
    IconPath = ItemData.Icon,
    BgPath = ItemBgPath,
    Rare = ItemData.Rare
  }
  return ItemUIInfo
end

function c_UMG_Common_Item_Base:_UpdateFrame_MarkedVisibility()
  if self.TagName_Slot_Marked ~= "None" or self.TagName_Slot_Reduce == "Reduce" then
    self:SetWidgetLuaBindingValue("Frame_Marked_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    if self.WidgetBP and self.WidgetBP.Frame_Marked then
      self.WidgetBP.Frame_Marked:WBPSetActive(true)
    end
  else
    self:SetWidgetLuaBindingValue("Frame_Marked_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Common_Item_Base:_UnRegisterReduceButtonHandle()
  if self.ReduceButtonHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ReduceButtonHandle)
    self.ReduceButtonHandle = nil
  end
end

function c_UMG_Common_Item_Base:_InitAnimationState()
  if not self.WidgetBP then
    return
  end
  if self.WidgetBP.Reset then
    for _, AnimationName in ipairs(NeedStopAnimationNameList) do
      if self.WidgetBP[AnimationName] then
        self:StopAnimation(AnimationName)
      end
    end
    self.WidgetBP:PlayAnimation(self.WidgetBP.Reset)
  end
  if self.WidgetBP.Hover and self.WidgetBP.Hover.Img_Hover then
    self.WidgetBP.Hover.Img_Hover:SetRenderOpacity(0)
  end
end

function c_UMG_Common_Item_Base:SetItemRare(Rare)
  if self.WidgetBP.ItemContent and self.WidgetBP.ItemContent.VX_Gold then
    if Rare == _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
      self.WidgetBP.ItemContent.VX_Gold:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self.WidgetBP.ItemContent.VX_Gold:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Common_Item_Base:BindEvent_Slot_Reduce_Btn_ClickArea_OnClicked()
  self.Delegate_ButtonClicked_Btn_Reduce:ExecuteIfBind()
end

function c_UMG_Common_Item_Base:BindEvent_ShowTipsBtn_OnClicked()
  self.Delegate_ButtonClicked_ShowTipsBtn:ExecuteIfBind()
end

function c_UMG_Common_Item_Base:BindEvent_Btn_ClickArea_OnClicked()
  self.Delegate_ButtonClicked_Btn_ClickArea:ExecuteIfBind()
end

local CommonTagConfig = {
  Double = {
    TransID = 1010600087,
    BgColorIndex = 1,
    TextColorIndex = 1
  },
  FirstClear = {
    TransID = 1930600005,
    BgColorIndex = 2,
    TextColorIndex = 2
  },
  Activity = {
    TransID = 1030000107,
    BgColorIndex = 9,
    TextColorIndex = 9
  }
}

function c_UMG_Common_Item_Base:ParseTagParams_TextTag(Widget, CommonTagName)
  CommonTagName = CommonTagName or "Double"
  local Config = CommonTagConfig[CommonTagName]
  if Config then
    if not (Widget.ImgBgColor and Widget.TextColor and Widget.Img_Bg) or not Widget.Text_CornerTag then
      return
    end
    local ImgBgColorTable = Widget.ImgBgColor:ToTable()
    local TextColorTable = Widget.TextColor:ToTable()
    local ItemBgColor = ImgBgColorTable[Config.BgColorIndex]
    local TextColor = TextColorTable[Config.TextColorIndex]
    Widget.Img_Bg:SetColorAndOpacity(ItemBgColor)
    Widget.Text_CornerTag:SetColorAndOpacity(TextColor)
    Widget.Text_CornerTag:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Config.TransID))
  else
    _SP.Logger.LogWarn("c_UMG_Common_Item_Base:ParseTagParams_TextTag() - Could not find CommonTagName %s", tostring(CommonTagName))
  end
end

function c_UMG_Common_Item_Base:ParseTagParams_ComposeLimit(Widget, NumText)
  if NumText then
    Widget.RichTxtSynthesizedCost:SetText(NumText)
  else
    _SP.Logger.LogWarn("c_UMG_Common_Item_Base:ParseTagParams_ComposeLimit() - Could not find NumText")
  end
end

function c_UMG_Common_Item_Base:ParseTagParams_TempChar(Widget, IconPath)
  if IconPath then
    self.IconLoader:LoadIcon(IconPath, self, self._OnLoadedFinished, Widget.Img_Tag)
  else
    _SP.Logger.Log("c_UMG_Common_Item_Base:ParseTagParams_TempChar() - Could not find IconPath")
  end
end

function c_UMG_Common_Item_Base:ParseTagParams_Received(Widget, State)
  Widget:WBPSetState(State or 0)
end

function c_UMG_Common_Item_Base:ParseTagParams_Reduce(Widget)
  if Widget.UMG_Common_Btn_Reduce and Widget.UMG_Common_Btn_Reduce.Btn_ClickArea then
    self:_UnRegisterReduceButtonHandle()
    self.ReduceButtonHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_Btn_Reduce.Btn_ClickArea.OnClicked, self, self.BindEvent_Slot_Reduce_Btn_ClickArea_OnClicked)
  end
end

function c_UMG_Common_Item_Base:ParseTagParams_MonthCard(Widget)
  if not Widget then
    return
  end
  if Widget.Common_In then
    Widget:PlayAnimation(Widget.Common_In)
  end
end

function c_UMG_Common_Item_Base:ParseTagParams_CharacterCoreEquipment(Widget, IsLocked, OwnerIcon, RefineLv, RefineMax)
  Widget.ItemState:WBPSetActive(IsLocked)
  Widget.ItemState:SetVisibility(IsLocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if OwnerIcon and "" ~= OwnerIcon then
    Widget.OwenerHead:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.IconLoader:LoadIcon(OwnerIcon, self, self._OnLoadedFinished, Widget.Img_OwnerHead)
  else
    Widget.OwenerHead:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if not RefineLv and not RefineMax then
    Widget.Refine_Item:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  Widget.Refine_Item:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local Index = 0
  if 0 == RefineLv then
    Index = 0
  elseif RefineLv == RefineMax then
    Index = 5
  else
    Index = 3
  end
  for i = 1, 5 do
    if i <= Index then
      Widget["DecoActive_" .. i]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget["DecoActive_" .. i]:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Common_Item_Base:ParseTagParams_CharacterIdentity(Widget, CharacterElementIcon, InTeam, CharacterGuideBookIcon)
  Widget.Img_InFormation:SetVisibility(InTeam and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if CharacterGuideBookIcon then
    Widget.Img_CharacterGuideBook:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.IconLoader:LoadIcon(CharacterGuideBookIcon, self, self._OnLoadedFinished, Widget.Img_CharacterGuideBook)
  else
    Widget.Img_CharacterGuideBook:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if CharacterElementIcon then
    Widget.Overlay_Attribute:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.IconLoader:LoadIcon(CharacterElementIcon, self, self._OnLoadedFinished, Widget.Img_Attribute)
  else
    Widget.Overlay_Attribute:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

return c_UMG_Common_Item_Base
