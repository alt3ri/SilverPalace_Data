local c_UMG_NewsPaper_Paper = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)
local Enum_Newspaper_UI_Type = {MainUI = 1, HistoryUI = 2}
local SLOT_PANEL_CONTENT_VISIBILITY = {
  "Item1_Panel_Content_Visibility",
  "Item2_Panel_Content_Visibility",
  "Item3_Panel_Content_Visibility",
  "Item4_Panel_Content_Visibility"
}
local SLOT_PANEL_PAPER_VISIBILITY = {
  "Item1_Panel_Paper_Visibility",
  "Item2_Panel_Paper_Visibility",
  "Item3_Panel_Paper_Visibility",
  "Item4_Panel_Paper_Visibility"
}
local SLOT_PANEL_NONE_VISIBILITY = {
  "Item1_Panel_None_Visibility",
  "Item2_Panel_None_Visibility",
  "Item3_Panel_None_Visibility",
  "Item4_Panel_None_Visibility"
}
local SLOT_BTN_CHECK_VISIBILITY = {
  "Item1_Btn_Check_Visibility",
  "Item2_Btn_Check_Visibility",
  "Item3_Btn_Check_Visibility",
  "Item4_Btn_Check_Visibility"
}
local SLOT_BTN_CLICK_AREA_VISIBILITY = {
  "Item1_Btn_ClickArea_Visibility",
  "Item2_Btn_ClickArea_Visibility",
  "Item3_Btn_ClickArea_Visibility",
  "Item4_Btn_ClickArea_Visibility"
}
local SLOT_TEXT_PAPER_TEXT = {
  "Item1_Text_Paper_Text",
  "Item2_Text_Paper_Text",
  "Item3_Text_Paper_Text",
  "Item4_Text_Paper_Text"
}
local SLOT_IMG_PICTURE_BRUSH = {
  "Item1_Img_Picture_SetBrushFromTexture",
  "Item2_Img_Picture_SetBrushFromTexture",
  "Item3_Img_Picture_SetBrushFromTexture",
  "Item4_Img_Picture_SetBrushFromTexture"
}
local SLOT_IMG_PICTURE_VISIBILITY = {
  "Item1_Img_Picture_Visibility",
  "Item2_Img_Picture_Visibility",
  "Item3_Img_Picture_Visibility",
  "Item4_Img_Picture_Visibility"
}
local SLOT_IMG_TEXT_BRUSH = {
  "Item1_Img_Text_SetBrushFromTexture",
  "Item2_Img_Text_SetBrushFromTexture",
  "Item3_Img_Text_SetBrushFromTexture",
  "Item4_Img_Text_SetBrushFromTexture"
}
local SLOT_IMG_TEXT_VISIBILITY = {
  "Item1_Img_Text_Visibility",
  "Item2_Img_Text_Visibility",
  "Item3_Img_Text_Visibility",
  "Item4_Img_Text_Visibility"
}

function c_UMG_NewsPaper_Paper:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Item1_Panel_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item1_Text_Paper_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Item1_Img_Text_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Item1_Img_Text_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item1_Img_Picture_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item4_Btn_Check_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item1_Panel_None_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item2_Panel_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item2_Text_Paper_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Item2_Img_Text_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Item2_Img_Text_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item2_Img_Picture_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Item2_Img_Picture_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item4_Panel_Paper_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item2_Panel_None_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item3_Panel_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item3_Text_Paper_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Item3_Btn_Check_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item3_Img_Text_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Item3_Img_Text_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item3_Panel_None_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item3_Panel_Paper_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item4_Panel_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item4_Text_Paper_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Item4_Img_Text_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Item4_Img_Text_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item4_Panel_None_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item2_Btn_Check_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item2_Panel_Paper_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item1_Btn_Check_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item1_Img_Picture_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Item1_Panel_Paper_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item1_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item2_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item3_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item4_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.PeriodID = 0
  self.SlotDatas = {
    nil,
    nil,
    nil,
    nil
  }
  self.SlotCount = 4
  self.ImageFieldBySlot = {
    [1] = "Image_Main",
    [2] = "Image_Sub1",
    [3] = "Image_Sub2",
    [4] = "Image_Sub3"
  }
  self.ItemPrefixBySlot = {
    [1] = "Item1",
    [2] = "Item2",
    [3] = "Item3",
    [4] = "Item4"
  }
  self.PictureLoadSeqs = {}
  self.PictureLoadHandles = {}
  self.TextImageLoadSeqs = {}
  self.TextImageLoadHandles = {}
  self.TagIconLoadHandles = {}
  self.TagIconLoadSeqs = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName or "UMG_NewsPaper_Paper")
end

function c_UMG_NewsPaper_Paper:OnUnInitialize()
  self:_UnregisterInputDeviceChanged()
  self:ReleaseAllPictureLoads()
  self:ReleaseAllTextImageLoads()
  self:ReleaseAllTagIconLoads()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.PeriodID = nil
  self.SlotDatas = nil
  self.ImageFieldBySlot = nil
  self.ItemPrefixBySlot = nil
  self.PictureLoadSeqs = nil
  self.PictureLoadHandles = nil
  self.TextImageLoadSeqs = nil
  self.TextImageLoadHandles = nil
  self.TagIconLoadHandles = nil
  self.TagIconLoadSeqs = nil
end

function c_UMG_NewsPaper_Paper:OnShow()
  self.CurrentInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:_RefreshOwnNavigationContext()
end

function c_UMG_NewsPaper_Paper:OnHidden()
  self:_UnregisterInputDeviceChanged()
end

function c_UMG_NewsPaper_Paper:_UnregisterInputDeviceChanged()
  if self.InputDeviceChangedHandle ~= nil then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self.CurrentInputDevice = nil
end

function c_UMG_NewsPaper_Paper:OnInputDeviceChanged(DeviceType)
  local PrevDevice = self.CurrentInputDevice
  if PrevDevice == DeviceType then
    return
  end
  self.CurrentInputDevice = DeviceType
  if PrevDevice ~= UE.EHardwareDevicePrimaryType.Gamepad then
    return
  end
  self:_ClearPadSelectedSlot()
end

function c_UMG_NewsPaper_Paper:_ClearPadSelectedSlot()
  local MainUI = self:_GetNewspaperMainUI()
  local SlotIndex = nil ~= MainUI and nil ~= MainUI.GetPadSelectedSlot and MainUI:GetPadSelectedSlot() or nil
  if nil ~= SlotIndex then
    self:_SetSlotSelected(SlotIndex, false)
  end
  if nil ~= MainUI and nil ~= MainUI.SetPadSelectedSlot then
    MainUI:SetPadSelectedSlot(nil)
  end
end

function c_UMG_NewsPaper_Paper:SetPaperData(PeriodID, SlotDatas)
  if type(SlotDatas) ~= "table" then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper_Paper:SetPaperData] SlotDatas invalid")
    return
  end
  self:_RefreshOwnNavigationContext()
  self:RefreshPaperPeriod(PeriodID)
  for Index = 1, self.SlotCount do
    local SlotData = SlotDatas[Index]
    self.SlotDatas[Index] = SlotData
    self:_RefreshSlot(Index, SlotData)
  end
end

function c_UMG_NewsPaper_Paper:RefreshPaperPeriod(PeriodID)
  self.PeriodID = PeriodID or 0
  self:SetWidgetLuaBindingValue("Text_Number_Text", string.format("%02d", self.PeriodID))
end

function c_UMG_NewsPaper_Paper:RefreshPaperSlot(Index, SlotData)
  if type(Index) ~= "number" or Index < 1 or Index > self.SlotCount or 0 ~= Index % 1 then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper_Paper:RefreshPaperSlot] invalid Index=%s", tostring(Index))
    return
  end
  self.SlotDatas[Index] = SlotData
  self:_RefreshSlot(Index, SlotData)
end

function c_UMG_NewsPaper_Paper:HideAllCheckButtons()
  local SlotCount = self.SlotCount or 4
  for Index = 1, SlotCount do
    local Binding = SLOT_BTN_CHECK_VISIBILITY[Index]
    if nil ~= Binding then
      self:SetWidgetLuaBindingValue(Binding, UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_NewsPaper_Paper:ReleaseAllPictureLoads()
  local Handles = self.PictureLoadHandles
  if nil == Handles then
    return
  end
  local IconLoader = self.IconLoader
  for Index, Handle in pairs(Handles) do
    if nil ~= IconLoader and nil ~= Handle then
      IconLoader:ReleaseHandle(Handle)
    end
    Handles[Index] = nil
  end
end

function c_UMG_NewsPaper_Paper:ReleaseAllTextImageLoads()
  local Handles = self.TextImageLoadHandles
  if nil == Handles then
    return
  end
  local IconLoader = self.IconLoader
  for Index, Handle in pairs(Handles) do
    if nil ~= IconLoader and nil ~= Handle then
      IconLoader:ReleaseHandle(Handle)
    end
    Handles[Index] = nil
  end
end

function c_UMG_NewsPaper_Paper:ReleaseAllTagIconLoads()
  local HandlesBySlot = self.TagIconLoadHandles
  if nil == HandlesBySlot then
    return
  end
  for SlotIndex, Handles in pairs(HandlesBySlot) do
    if type(Handles) == "table" then
      for EntryIndex, _ in pairs(Handles) do
        self:_ReleaseTagIconLoad(SlotIndex, EntryIndex)
      end
    end
    HandlesBySlot[SlotIndex] = nil
  end
end

function c_UMG_NewsPaper_Paper:_ReleaseSlotPictureLoad(Index)
  local Handles = self.PictureLoadHandles
  if nil == Handles then
    return
  end
  local Handle = Handles[Index]
  if nil ~= self.IconLoader and nil ~= Handle then
    self.IconLoader:ReleaseHandle(Handle)
  end
  Handles[Index] = nil
end

function c_UMG_NewsPaper_Paper:_ReleaseSlotTextImageLoad(Index)
  local Handles = self.TextImageLoadHandles
  if nil == Handles then
    return
  end
  local Handle = Handles[Index]
  if nil ~= self.IconLoader and nil ~= Handle then
    self.IconLoader:ReleaseHandle(Handle)
  end
  Handles[Index] = nil
end

function c_UMG_NewsPaper_Paper:_ReleaseSlotTagIconLoads(SlotIndex)
  local Handles = self.TagIconLoadHandles and self.TagIconLoadHandles[SlotIndex]
  if type(Handles) ~= "table" then
    return
  end
  for EntryIndex, _ in pairs(Handles) do
    self:_ReleaseTagIconLoad(SlotIndex, EntryIndex)
  end
  self.TagIconLoadHandles[SlotIndex] = nil
end

function c_UMG_NewsPaper_Paper:_ReleaseTagIconLoad(SlotIndex, EntryIndex)
  local HandlesBySlot = self.TagIconLoadHandles
  if nil == HandlesBySlot then
    return
  end
  local Handles = HandlesBySlot[SlotIndex]
  if type(Handles) ~= "table" then
    return
  end
  local Handle = Handles[EntryIndex]
  if nil ~= self.IconLoader and nil ~= Handle then
    self.IconLoader:ReleaseHandle(Handle)
  end
  Handles[EntryIndex] = nil
end

function c_UMG_NewsPaper_Paper:_IsEmptySlotData(SlotData)
  return nil == SlotData or type(SlotData.Config) ~= "table"
end

function c_UMG_NewsPaper_Paper:_SetSlotEmptyOrContent(Index, bHasContent)
  local ContentVis = bHasContent and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local NoneVis = bHasContent and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  local bReadonly = self:_GetUIType() == Enum_Newspaper_UI_Type.HistoryUI or self:_IsPanelPaperVisible() ~= true
  local PaperVis = bReadonly and UE.ESlateVisibility.Collapsed or ContentVis
  local ClickAreaVis = bReadonly and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.Visible
  self:SetWidgetLuaBindingValue(SLOT_PANEL_CONTENT_VISIBILITY[Index], ContentVis)
  self:SetWidgetLuaBindingValue(SLOT_PANEL_PAPER_VISIBILITY[Index], PaperVis)
  self:SetWidgetLuaBindingValue(SLOT_PANEL_NONE_VISIBILITY[Index], NoneVis)
  self:SetWidgetLuaBindingValue(SLOT_BTN_CLICK_AREA_VISIBILITY[Index], ClickAreaVis)
  self:_SetSlotNavigationContext(Index, bHasContent)
end

function c_UMG_NewsPaper_Paper:_SetSlotNavigationContext(Index, bHasContent)
  local Prefix = self.ItemPrefixBySlot and self.ItemPrefixBySlot[Index]
  local Item = nil ~= Prefix and self.WidgetBP and self.WidgetBP[Prefix] or nil
  if nil == Item then
    return
  end
  local uiType = self:_GetUIType()
  local ContextId = 1
  if uiType == Enum_Newspaper_UI_Type.MainUI then
    local bListEmpty = self:_IsMainInfoListEmpty()
    if bHasContent then
      ContextId = bListEmpty and 4 or 2
    else
      ContextId = bListEmpty and 3 or 1
    end
  elseif uiType == Enum_Newspaper_UI_Type.HistoryUI then
    ContextId = 5
  end
  _SP.UIManager:SetNavigationContextId(Item, ContextId, false)
end

function c_UMG_NewsPaper_Paper:RefreshSlotNavigationContexts()
  local SlotCount = self.SlotCount or 4
  for Index = 1, SlotCount do
    local SlotData = self.SlotDatas and self.SlotDatas[Index]
    self:_SetSlotNavigationContext(Index, not self:_IsEmptySlotData(SlotData))
  end
end

function c_UMG_NewsPaper_Paper:_IsPanelPaperVisible()
  local Parent = self.GetParentController and self:GetParentController() or nil
  if nil == Parent or nil == Parent.IsPanelPaperVisible then
    return true
  end
  return Parent:IsPanelPaperVisible() == true
end

function c_UMG_NewsPaper_Paper:_IsMainInfoListEmpty()
  local Parent = self.GetParentController and self:GetParentController() or nil
  if nil == Parent or nil == Parent.IsInfoListEmpty then
    return true
  end
  return Parent:IsInfoListEmpty() == true
end

function c_UMG_NewsPaper_Paper:_GetUIType()
  local Parent = self.GetParentController ~= nil and self:GetParentController() or nil
  if nil == Parent or Parent.WidgetName == "UMG_NewsPaper" then
    return Enum_Newspaper_UI_Type.MainUI
  else
    return Enum_Newspaper_UI_Type.HistoryUI
  end
end

function c_UMG_NewsPaper_Paper:_RefreshOwnNavigationContext()
  if self.WidgetBP == nil then
    return
  end
  local UIType = self:_GetUIType()
  if UIType == Enum_Newspaper_UI_Type.MainUI then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
  elseif UIType == Enum_Newspaper_UI_Type.HistoryUI then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, false)
    self:RefreshSlotNavigationContexts()
  end
end

function c_UMG_NewsPaper_Paper:_IsGamepadInput()
  local Device = _SP.GameSettingSystem ~= nil and _SP.GameSettingSystem:GetCurrentInputDevice() or nil
  return Device == UE.EHardwareDevicePrimaryType.Gamepad
end

function c_UMG_NewsPaper_Paper:_RefreshSlotTitle(Index, Config)
  local TitleID = Config and Config.Title
  if type(TitleID) ~= "number" or TitleID <= 0 then
    TitleID = 0
  end
  self:SetWidgetLuaBindingLocalizedText(SLOT_TEXT_PAPER_TEXT[Index], TitleID)
end

function c_UMG_NewsPaper_Paper:_HasSlotPictureWidget(Index)
  local Prefix = self.ItemPrefixBySlot and self.ItemPrefixBySlot[Index]
  if nil == Prefix then
    return false
  end
  local Item = self.WidgetBP and self.WidgetBP[Prefix]
  return nil ~= Item and nil ~= Item.Img_Picture
end

function c_UMG_NewsPaper_Paper:_RefreshSlotPicture(Index, SlotData)
  if not self:_HasSlotPictureWidget(Index) then
    return
  end
  local Path = SlotData and SlotData.TagMessagePicPath
  local BindingKey = SLOT_IMG_PICTURE_BRUSH[Index]
  local VisKey = SLOT_IMG_PICTURE_VISIBILITY[Index]
  if type(Path) ~= "string" or "" == Path then
    self:_ReleaseSlotPictureLoad(Index)
    self.PictureLoadSeqs = self.PictureLoadSeqs or {}
    self.PictureLoadSeqs[Index] = (self.PictureLoadSeqs[Index] or 0) + 1
    self:SetWidgetLuaBindingValue(VisKey, UE.ESlateVisibility.Collapsed)
    return
  end
  self:_ReleaseSlotPictureLoad(Index)
  self:SetWidgetLuaBindingValue(VisKey, UE.ESlateVisibility.Collapsed)
  local Seq = (self.PictureLoadSeqs and self.PictureLoadSeqs[Index] or 0) + 1
  self.PictureLoadSeqs = self.PictureLoadSeqs or {}
  self.PictureLoadSeqs[Index] = Seq
  if self.IconLoader == nil then
    return
  end
  local Handle = self.IconLoader:LoadIcon(Path, self, self.OnSlotPictureLoaded, {
    Index = Index,
    Seq = Seq,
    BindingKey = BindingKey,
    VisKey = VisKey
  })
  self.PictureLoadHandles = self.PictureLoadHandles or {}
  if nil ~= Handle then
    self.PictureLoadHandles[Index] = Handle
  end
end

function c_UMG_NewsPaper_Paper:OnSlotPictureLoaded(Texture, UserData)
  if type(UserData) ~= "table" then
    return
  end
  local Index = UserData.Index
  if self.PictureLoadHandles ~= nil then
    self.PictureLoadHandles[Index] = nil
  end
  if nil == self.PictureLoadSeqs or self.PictureLoadSeqs[Index] ~= UserData.Seq then
    return
  end
  local VisKey = UserData.VisKey
  if nil == Texture then
    if type(VisKey) == "string" then
      self:SetWidgetLuaBindingValue(VisKey, UE.ESlateVisibility.Collapsed)
    end
    return
  end
  self:SetWidgetLuaBindingValue(UserData.BindingKey, Texture)
  if type(VisKey) == "string" then
    self:SetWidgetLuaBindingValue(VisKey, UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_NewsPaper_Paper:_RefreshSlotTextImage(Index, Config)
  local FieldName = self.ImageFieldBySlot[Index]
  local Path = Config and FieldName and Config[FieldName]
  local BindingKey = SLOT_IMG_TEXT_BRUSH[Index]
  local VisKey = SLOT_IMG_TEXT_VISIBILITY[Index]
  if type(Path) ~= "string" or "" == Path then
    self:_ReleaseSlotTextImageLoad(Index)
    self.TextImageLoadSeqs = self.TextImageLoadSeqs or {}
    self.TextImageLoadSeqs[Index] = (self.TextImageLoadSeqs[Index] or 0) + 1
    self:SetWidgetLuaBindingValue(VisKey, UE.ESlateVisibility.Collapsed)
    return
  end
  self:_ReleaseSlotTextImageLoad(Index)
  self:SetWidgetLuaBindingValue(VisKey, UE.ESlateVisibility.Collapsed)
  local Seq = (self.TextImageLoadSeqs and self.TextImageLoadSeqs[Index] or 0) + 1
  self.TextImageLoadSeqs = self.TextImageLoadSeqs or {}
  self.TextImageLoadSeqs[Index] = Seq
  if self.IconLoader == nil then
    return
  end
  local Handle = self.IconLoader:LoadIcon(Path, self, self.OnSlotTextImageLoaded, {
    Index = Index,
    Seq = Seq,
    BindingKey = BindingKey,
    VisKey = VisKey
  })
  self.TextImageLoadHandles = self.TextImageLoadHandles or {}
  if nil ~= Handle then
    self.TextImageLoadHandles[Index] = Handle
  end
end

function c_UMG_NewsPaper_Paper:OnSlotTextImageLoaded(Texture, UserData)
  if type(UserData) ~= "table" then
    return
  end
  local Index = UserData.Index
  if self.TextImageLoadHandles ~= nil then
    self.TextImageLoadHandles[Index] = nil
  end
  if nil == self.TextImageLoadSeqs or self.TextImageLoadSeqs[Index] ~= UserData.Seq then
    return
  end
  local VisKey = UserData.VisKey
  if nil == Texture then
    if type(VisKey) == "string" then
      self:SetWidgetLuaBindingValue(VisKey, UE.ESlateVisibility.Collapsed)
    end
    return
  end
  self:SetWidgetLuaBindingValue(UserData.BindingKey, Texture)
  if type(VisKey) == "string" then
    self:SetWidgetLuaBindingValue(VisKey, UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_NewsPaper_Paper:_GetTagListWidget(Index)
  local Item = self.WidgetBP and self.WidgetBP[self.ItemPrefixBySlot[Index]]
  if nil == Item then
    return nil
  end
  if nil ~= Item.UniFallView_Tag then
    return Item.UniFallView_Tag
  end
  if nil ~= Item.UI_Tag and nil ~= Item.UI_Tag.UniFallView_Tag then
    return Item.UI_Tag.UniFallView_Tag
  end
  return nil
end

function c_UMG_NewsPaper_Paper:_RefreshSlotTags(Index, Config)
  local List = self:_GetTagListWidget(Index)
  if nil == List or nil == List.BP_SetListItems then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper_Paper:_RefreshSlotTags] UniFallView_Tag missing Index=%d", Index)
    return
  end
  self:_ReleaseSlotTagIconLoads(Index)
  local Tags = Config and type(Config.Tags) == "table" and Config.Tags or {}
  List:BP_SetListItems(#Tags)
end

function c_UMG_NewsPaper_Paper:_GetSlotTagID(SlotIndex, EntryIndex)
  local SlotData = self.SlotDatas and self.SlotDatas[SlotIndex]
  local Tags = SlotData and SlotData.Config and SlotData.Config.Tags
  if type(Tags) ~= "table" then
    return nil
  end
  local TagID = Tags[EntryIndex + 1]
  if type(TagID) ~= "number" or TagID <= 0 then
    return nil
  end
  return TagID
end

function c_UMG_NewsPaper_Paper:_OnTagEntryInitialized(SlotIndex, EntryIndex, EntryWidget)
  if nil == EntryWidget then
    return
  end
  local Index = tonumber(EntryIndex)
  if nil == Index then
    return
  end
  Index = math.floor(Index)
  self:_ReleaseTagIconLoad(SlotIndex, Index)
  local TagID = self:_GetSlotTagID(SlotIndex, Index)
  if nil == TagID then
    return
  end
  local TagRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_Newspaper_Tag, TagID)
  if nil == TagRow then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper_Paper:_OnTagEntryInitialized] C_Newspaper_Tag missing TagID=%s Slot=%d Entry=%d", tostring(TagID), SlotIndex, Index)
    return
  end
  if type(TagRow.BgColor) == "string" and TagRow.BgColor ~= "" and nil ~= EntryWidget.Img_Tag_Bg then
    local Color = _SP.UIUtil.HexToFLinearColor(TagRow.BgColor)
    if nil ~= Color and EntryWidget.Img_Tag_Bg.SetColorAndOpacity then
      EntryWidget.Img_Tag_Bg:SetColorAndOpacity(Color)
    end
  end
  local IconPath = TagRow.IconPath
  if type(IconPath) ~= "string" or "" == IconPath then
    return
  end
  if nil == self.IconLoader or nil == EntryWidget.Img_Icon then
    return
  end
  self.TagIconLoadSeqs = self.TagIconLoadSeqs or {}
  self.TagIconLoadSeqs[SlotIndex] = self.TagIconLoadSeqs[SlotIndex] or {}
  local Seq = (self.TagIconLoadSeqs[SlotIndex][Index] or 0) + 1
  self.TagIconLoadSeqs[SlotIndex][Index] = Seq
  local Handle = self.IconLoader:LoadIcon(IconPath, self, self.OnTagIconLoaded, {
    SlotIndex = SlotIndex,
    EntryIndex = Index,
    Seq = Seq
  })
  self.TagIconLoadHandles = self.TagIconLoadHandles or {}
  self.TagIconLoadHandles[SlotIndex] = self.TagIconLoadHandles[SlotIndex] or {}
  if nil ~= Handle then
    self.TagIconLoadHandles[SlotIndex][Index] = Handle
  end
end

function c_UMG_NewsPaper_Paper:OnTagIconLoaded(Texture, UserData)
  if type(UserData) ~= "table" then
    return
  end
  local SlotIndex = UserData.SlotIndex
  local EntryIndex = UserData.EntryIndex
  if self.TagIconLoadHandles ~= nil and self.TagIconLoadHandles[SlotIndex] ~= nil then
    self.TagIconLoadHandles[SlotIndex][EntryIndex] = nil
  end
  if nil == self.TagIconLoadSeqs or nil == self.TagIconLoadSeqs[SlotIndex] or self.TagIconLoadSeqs[SlotIndex][EntryIndex] ~= UserData.Seq then
    return
  end
  if nil == Texture then
    return
  end
  local List = self:_GetTagListWidget(SlotIndex)
  local EntryWidget = List and List.GetEntryWidgetFromItem and List:GetEntryWidgetFromItem(EntryIndex)
  if nil ~= EntryWidget and nil ~= EntryWidget.Img_Icon and EntryWidget.Img_Icon.SetBrushFromTexture then
    EntryWidget.Img_Icon:SetBrushFromTexture(Texture)
  end
end

function c_UMG_NewsPaper_Paper:_OnTagEntryReleased(SlotIndex, EntryIndex)
  local Index = tonumber(EntryIndex)
  if nil == Index then
    return
  end
  Index = math.floor(Index)
  self:_ReleaseTagIconLoad(SlotIndex, Index)
  if nil ~= self.TagIconLoadSeqs and nil ~= self.TagIconLoadSeqs[SlotIndex] then
    self.TagIconLoadSeqs[SlotIndex][Index] = (self.TagIconLoadSeqs[SlotIndex][Index] or 0) + 1
  end
end

function c_UMG_NewsPaper_Paper:_RefreshSlot(Index, SlotData)
  if self:_IsEmptySlotData(SlotData) then
    self:_SetSlotEmptyOrContent(Index, false)
    self:_RefreshSlotTitle(Index, nil)
    self:_RefreshSlotPicture(Index, nil)
    self:_RefreshSlotTextImage(Index, nil)
    self:_RefreshSlotTags(Index, nil)
    return
  end
  self:_SetSlotEmptyOrContent(Index, true)
  self:_RefreshSlotTitle(Index, SlotData.Config)
  self:_RefreshSlotPicture(Index, SlotData)
  self:_RefreshSlotTextImage(Index, SlotData.Config)
  self:_RefreshSlotTags(Index, SlotData.Config)
end

function c_UMG_NewsPaper_Paper:BindEvent_Item1_UniFallView_Tag_BP_OnEntryInitialized(EntryIndex, EntryWidget, EntryControllerID)
  self:_OnTagEntryInitialized(1, EntryIndex, EntryWidget)
end

function c_UMG_NewsPaper_Paper:BindEvent_Item1_UniFallView_Tag_BP_OnEntryReleased(EntryIndex, EntryWidget, EntryControllerID)
  self:_OnTagEntryReleased(1, EntryIndex)
end

function c_UMG_NewsPaper_Paper:BindEvent_Item1_UniFallView_Tag_BP_OnListInitFinished()
end

function c_UMG_NewsPaper_Paper:BindEvent_Item2_UniFallView_Tag_BP_OnEntryInitialized(EntryIndex, EntryWidget, EntryControllerID)
  self:_OnTagEntryInitialized(2, EntryIndex, EntryWidget)
end

function c_UMG_NewsPaper_Paper:BindEvent_Item2_UniFallView_Tag_BP_OnEntryReleased(EntryIndex, EntryWidget, EntryControllerID)
  self:_OnTagEntryReleased(2, EntryIndex)
end

function c_UMG_NewsPaper_Paper:BindEvent_Item2_UniFallView_Tag_BP_OnListInitFinished()
end

function c_UMG_NewsPaper_Paper:BindEvent_Item3_UniFallView_Tag_BP_OnEntryInitialized(EntryIndex, EntryWidget, EntryControllerID)
  self:_OnTagEntryInitialized(3, EntryIndex, EntryWidget)
end

function c_UMG_NewsPaper_Paper:BindEvent_Item3_UniFallView_Tag_BP_OnEntryReleased(EntryIndex, EntryWidget, EntryControllerID)
  self:_OnTagEntryReleased(3, EntryIndex)
end

function c_UMG_NewsPaper_Paper:BindEvent_Item3_UniFallView_Tag_BP_OnListInitFinished()
end

function c_UMG_NewsPaper_Paper:BindEvent_Item4_UniFallView_Tag_BP_OnEntryInitialized(EntryIndex, EntryWidget, EntryControllerID)
  self:_OnTagEntryInitialized(4, EntryIndex, EntryWidget)
end

function c_UMG_NewsPaper_Paper:BindEvent_Item4_UniFallView_Tag_BP_OnEntryReleased(EntryIndex, EntryWidget, EntryControllerID)
  self:_OnTagEntryReleased(4, EntryIndex)
end

function c_UMG_NewsPaper_Paper:BindEvent_Item4_UniFallView_Tag_BP_OnListInitFinished()
end

function c_UMG_NewsPaper_Paper:_OpenSlotPopup(SlotIndex)
  local SlotData = self.SlotDatas and self.SlotDatas[SlotIndex]
  if self:_IsEmptySlotData(SlotData) then
    return
  end
  local NewspaperUI = self:GetParentSubModule()
  if nil == NewspaperUI or nil == NewspaperUI.OpenNewspaperPopup then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper_Paper:_OpenSlotPopup] OpenNewspaperPopup missing slot=%s", tostring(SlotIndex))
    return
  end
  NewspaperUI:OpenNewspaperPopup(SlotData)
end

function c_UMG_NewsPaper_Paper:BindEvent_Item1_Btn_Check_ButtonClickedEvent()
  self:_OpenSlotPopup(1)
end

function c_UMG_NewsPaper_Paper:BindEvent_Item2_Btn_Check_ButtonClickedEvent()
  self:_OpenSlotPopup(2)
end

function c_UMG_NewsPaper_Paper:BindEvent_Item3_Btn_Check_ButtonClickedEvent()
  self:_OpenSlotPopup(3)
end

function c_UMG_NewsPaper_Paper:BindEvent_Item4_Btn_Check_ButtonClickedEvent()
  self:_OpenSlotPopup(4)
end

function c_UMG_NewsPaper_Paper:_GetNewspaperMainUI()
  local NewspaperUI = self:GetParentSubModule()
  if nil == NewspaperUI or nil == NewspaperUI.GetSubModuleSystem then
    return nil
  end
  return NewspaperUI:GetSubModuleSystem("NewspaperMainUI")
end

function c_UMG_NewsPaper_Paper:_SetSlotSelected(SlotIndex, bSelected)
  local Prefix = self.ItemPrefixBySlot and self.ItemPrefixBySlot[SlotIndex]
  local Item = nil ~= Prefix and self.WidgetBP and self.WidgetBP[Prefix] or nil
  if nil == Item or nil == Item.WBPSetSelect then
    return
  end
  Item:WBPSetSelect(true == bSelected)
end

function c_UMG_NewsPaper_Paper:_OnGamepadEnterClicked(SlotIndex)
  if type(SlotIndex) ~= "number" or SlotIndex < 1 or SlotIndex > self.SlotCount or 0 ~= SlotIndex % 1 then
    return
  end
  local Parent = self.GetParentController and self:GetParentController() or nil
  if nil ~= Parent and nil ~= Parent.IsPublishFlowNone and Parent:IsPublishFlowNone() ~= true then
    return
  end
  local MainUI = self:_GetNewspaperMainUI()
  local PrevSlot = nil ~= MainUI and nil ~= MainUI.GetPadSelectedSlot and MainUI:GetPadSelectedSlot() or nil
  if PrevSlot == SlotIndex then
    return
  end
  if nil ~= PrevSlot then
    self:_SetSlotSelected(PrevSlot, false)
  end
  self:_SetSlotSelected(SlotIndex, true)
  if nil ~= MainUI and nil ~= MainUI.SetPadSelectedSlot then
    MainUI:SetPadSelectedSlot(SlotIndex)
  end
end

function c_UMG_NewsPaper_Paper:BindEvent_Item1_Btn_Gamepad_Enter_OnClicked()
  self:_OnGamepadEnterClicked(1)
end

function c_UMG_NewsPaper_Paper:BindEvent_Item2_Btn_Gamepad_Enter_OnClicked()
  self:_OnGamepadEnterClicked(2)
end

function c_UMG_NewsPaper_Paper:BindEvent_Item3_Btn_Gamepad_Enter_OnClicked()
  self:_OnGamepadEnterClicked(3)
end

function c_UMG_NewsPaper_Paper:BindEvent_Item4_Btn_Gamepad_Enter_OnClicked()
  self:_OnGamepadEnterClicked(4)
end

function c_UMG_NewsPaper_Paper:_OnClickAreaClicked()
  if self:_GetUIType() ~= Enum_Newspaper_UI_Type.MainUI or not self:_IsGamepadInput() then
    return
  end
  local Parent = self:GetParentController()
  if nil ~= Parent and nil ~= Parent.SwitchFocusToRightList then
    Parent:SwitchFocusToRightList()
  end
end

function c_UMG_NewsPaper_Paper:_OnGamepadRemoveClicked()
  if self:_GetUIType() ~= Enum_Newspaper_UI_Type.MainUI or not self:_IsGamepadInput() then
    return
  end
  local Parent = self:GetParentController()
  if nil ~= Parent and nil ~= Parent.RemovePadSelectedSlotMessage then
    Parent:RemovePadSelectedSlotMessage()
  end
end

function c_UMG_NewsPaper_Paper:BindEvent_Item1_Btn_ClickArea_OnClicked()
  self:_OnClickAreaClicked()
end

function c_UMG_NewsPaper_Paper:BindEvent_Item2_Btn_ClickArea_OnClicked()
  self:_OnClickAreaClicked()
end

function c_UMG_NewsPaper_Paper:BindEvent_Item3_Btn_ClickArea_OnClicked()
  self:_OnClickAreaClicked()
end

function c_UMG_NewsPaper_Paper:BindEvent_Item4_Btn_ClickArea_OnClicked()
  self:_OnClickAreaClicked()
end

function c_UMG_NewsPaper_Paper:BindEvent_Item1_Btn_Gamepad_Remove_OnClicked()
  self:_OnGamepadRemoveClicked()
end

function c_UMG_NewsPaper_Paper:BindEvent_Item2_Btn_Gamepad_Remove_OnClicked()
  self:_OnGamepadRemoveClicked()
end

function c_UMG_NewsPaper_Paper:BindEvent_Item3_Btn_Gamepad_Remove_OnClicked()
  self:_OnGamepadRemoveClicked()
end

function c_UMG_NewsPaper_Paper:BindEvent_Item4_Btn_Gamepad_Remove_OnClicked()
  self:_OnGamepadRemoveClicked()
end

return c_UMG_NewsPaper_Paper
