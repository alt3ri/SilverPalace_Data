local c_UMG_RealtySystem_Invite_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

local function SetWidgetShow(Widget, bShow)
  if Widget and Widget.SetVisibility then
    Widget:SetVisibility(bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

local CharacterState = {
  CurButler = 1,
  CurLive = 2,
  Free = 3,
  OtherButler = 4,
  OtherLive = 5,
  GenderLimit = 6,
  HouseFull = 7,
  Lock = 8,
  Max = 10
}
local SkillState = {
  Lock = 1,
  Deactive = 2,
  Active = 3
}
local AvatarItemMax = 5
local SkillItemMax = 10

function c_UMG_RealtySystem_Invite_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    StewardSkills_List_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StewardSkills_List_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Skill_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_IconColor_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_IconColor_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Grade_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_CheckIn_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_CheckIn_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Move_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Move_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Set_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Set_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Set_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StewardSkills_List_SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    StewardSkills_List_Text_SkillNum_NotPurchase_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StewardSkills_List_Text_Activate_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StewardSkills_List_Text_SkillNum_Purchase_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Sw_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    VB_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Empty_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Empty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.CommonTop = self.ViewModel:GetWidgetLuaObject("UMG_Common_Top")
  self.TopInfo = self.ViewModel:GetWidgetLuaObject("UMG_Common_TopInfo_Group")
  self.SysHBUI = self:GetSubModuleSystem("SysButlerUI")
  self.SMHB = self:GetOtherSubModule("HomesteadButler")
  self.SysHBData = self.SMHB and self.SMHB:GetSubModuleSystem("HomesteadButler")
  self.SMAffinityTips = self:GetOtherSubModule("AffinityTips")
  self.SMHomestead = self:GetOtherSubModule("Homestead")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("Text_Level_Text", 1951000054)
  self:SetWidgetLuaBindingLocalizedText("Btn_CheckIn_Text_Info_Text", 1925100031)
  self:SetWidgetLuaBindingLocalizedText("Btn_Move_Text_Info_Text", 1925100032)
  self:SetWidgetLuaBindingLocalizedText("Btn_Set_Text_Info_Text", 1925100033)
  self:SetWidgetLuaBindingLocalizedText("StewardSkills_List_Text_Title_Text", 1925100006)
  self:SetWidgetLuaBindingLocalizedText("Text_Skill_Text", 1925100267)
  self:SetWidgetLuaBindingLocalizedText("StewardSkills_List_Text_Activate_Text", 1925100269)
  self:SetWidgetLuaBindingLocalizedText("Empty_TextBlock_NoItemTips_Text", 1925100237)
  self:SetWidgetLuaBindingLocalizedText("StewardSkills_List_InputPrompt_WBPText", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("Btn_CheckIn_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Btn_Set_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Btn_Move_Key_Console_WBPText", 1000001003)
  SetWidgetShow(self.WidgetBP.StewardSkills_List.Text_Activate, true)
  if self.SMHB then
    self.HouseResidentHandle = self.SMHB:RegisterOnHouseResidentDelegate(self, self.OnHouseResident)
  end
  self.CharacterAffinityLevelAndStageMap = {}
  self.ListBindHandles = {}
  self.ListBindHandles[1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Item.BP_OnEntryInitialized, self, self.OnCharacterItemInit)
  self.ListBindHandles[2] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Item.BP_OnEntryReleased, self, self.OnCharacterItemRelease)
  self.ListBindHandles[3] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Avatar.BP_OnEntryInitialized, self, self.OnAvatarItemInit)
  self.ListBindHandles[4] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Avatar.BP_OnEntryReleased, self, self.OnAvatarItemRelease)
  self.ListBindHandles[5] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.StewardSkills_List.UniFallView_Skill.BP_OnEntryInitialized, self, self.OnSkillItemInit)
  self.ListBindHandles[6] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.StewardSkills_List.UniFallView_Skill.BP_OnEntryReleased, self, self.OnSkillItemRelease)
  self.BindCharacterClick = {}
  self.BindAvatarClick = {}
  self.BindSkillClick = {}
end

function c_UMG_RealtySystem_Invite_Main:OnUnInitialize()
  if self.HouseResidentHandle and self.SMHB then
    self.SMHB:UnRegisterOnHouseResidentDelegate(self.HouseResidentHandle)
    self.HouseResidentHandle = nil
  end
  for _, Handle in pairs(self.ListBindHandles) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
  end
  self.ListBindHandles = nil
  for _, Handle in pairs(self.BindCharacterClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
  end
  self.BindCharacterClick = nil
  for _, Handle in pairs(self.BindAvatarClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
  end
  self.BindAvatarClick = nil
  for _, Handle in pairs(self.BindSkillClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
  end
  self.BindSkillClick = nil
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_RealtySystem_Invite_Main:OnShow()
  if not (self.SysHBUI and self.SMHB) or not self.SysHBData then
    return
  end
  self.CurHouseId = self.SysHBData:GetCurrentHouseId()
  self.ButlerId = self.SMHB:GetHouseButlerCharacterUIDByHouseID(self.CurHouseId)
  if self.CommonTop then
    local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, self.CurHouseId)
    local HouseName = HouseData and HouseData.BusinessName
    self.CommonTop:SetCommonTitle(nil, HouseName, 1925100006)
    self.CommonTop:BindCloseBtnClick(self, self.TryExit)
  end
  if self.TopInfo then
    self.TopInfo:SetFeatureKey(nil)
    self.TopInfo:SetCurrencyInfoList({})
  end
  self.bCanmerInit = false
  self:InitCamera()
  self:ShowCharacterList()
  self:ShowResident()
  self:ShowSkill()
  self.ToastMsg, self.ToastParam = nil, nil
end

function c_UMG_RealtySystem_Invite_Main:OnHidden()
  self:ShowButlerModel()
  local HomesteadGuestSystem = self.SMHomestead and self.SMHomestead:GetHomesteadGuestSystem()
  if HomesteadGuestSystem then
    HomesteadGuestSystem:ReleaseHomesteadCamera()
  end
  self.bCanmerInit = false
  self.ToastMsg, self.ToastParam = nil, nil
end

function c_UMG_RealtySystem_Invite_Main:ShowCharacterList()
  self.CurCharacterIdx = 1
  self.CharacterDataList = {}
  self.UID2CharacterDataMap = {}
  local SMPlayerDetailData = self:GetOtherSubModule("PlayerDetailDataModule")
  if not SMPlayerDetailData then
    return
  end
  local CharacterMap = SMPlayerDetailData:GetCharacterDataMap()
  if not CharacterMap then
    return
  end
  for _, CharacterData in pairs(CharacterMap) do
    if not SMPlayerDetailData:IsMainCharacterID(CharacterData.character_id) then
      self.CharacterDataList[#self.CharacterDataList + 1] = CharacterData
      self.UID2CharacterDataMap[CharacterData.inst_id] = CharacterData
    end
  end
  self:UpdateCharacterState()
  self:UpdateCharacterAffinityMap()
  table.sort(self.CharacterDataList, function(a, b)
    return self:CharacterSort(a, b)
  end)
  for i, CharacterData in ipairs(self.CharacterDataList) do
    if CharacterData.inst_id == self.ButlerId then
      self.CurCharacterIdx = i
      break
    end
  end
  self:RefreshCharacterInfo(self.CharacterDataList[self.CurCharacterIdx])
  self:RefreshBtnState(self.CharacterDataList[self.CurCharacterIdx])
  self.WidgetBP.UniFallView_Item:BP_SetListItems(#self.CharacterDataList)
  self.WidgetBP.UniFallView_Item:BP_SetSelectedItem(self.CurCharacterIdx - 1)
  self:SetWidgetLuaBindingValue("VB_Right_Visibility", 0 == #self.CharacterDataList and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Empty_Visibility", #self.CharacterDataList > 0 and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_RealtySystem_Invite_Main:CharacterSort(Data1, Data2)
  local State1 = self.CharacterStateMap[Data1.character_id] or CharacterState.Max
  local State2 = self.CharacterStateMap[Data2.character_id] or CharacterState.Max
  if State1 == State2 then
    local AffinityData1 = self.CharacterAffinityLevelAndStageMap[Data1.character_id]
    local AffinityData2 = self.CharacterAffinityLevelAndStageMap[Data2.character_id]
    local AffinityLevel1 = AffinityData1 and AffinityData1.Level or 0
    local AffinityLevel2 = AffinityData2 and AffinityData2.Level or 0
    return AffinityLevel1 > AffinityLevel2
  else
    return State1 < State2
  end
end

function c_UMG_RealtySystem_Invite_Main:UpdateCharacterState()
  self.CharacterStateMap = self.CharacterStateMap or {}
  local ChangeList = {}
  local IsHouseFull = self.SMHB:IsHouseResidentAlreadyFull(self.CurHouseId)
  for _, CharacterData in pairs(self.CharacterDataList) do
    local State = CharacterState.Free
    if self.ButlerId == CharacterData.inst_id then
      State = CharacterState.CurButler
    else
      local HouseId = self.SMHB:GetCharacterResidentHouseID(CharacterData.character_id)
      if HouseId == self.CurHouseId then
        State = CharacterState.CurLive
      elseif not self.SMHB:IsHouseResidentAffinityLevelReachedByHouseID(self.CurHouseId, CharacterData.character_id) then
        State = CharacterState.Lock
      elseif IsHouseFull then
        State = CharacterState.HouseFull
      elseif not self.SMHB:IsHouseResidentGenderReached(CharacterData.character_id, self.CurHouseId) then
        State = CharacterState.GenderLimit
      elseif HouseId and HouseId > 0 then
        if self.SMHB:IsCharacterButler(CharacterData.character_id) then
          State = CharacterState.OtherButler
        else
          State = CharacterState.OtherLive
        end
      end
    end
    if self.CharacterStateMap[CharacterData.character_id] and self.CharacterStateMap[CharacterData.character_id] ~= State then
      ChangeList[#ChangeList + 1] = CharacterData.character_id
    end
    self.CharacterStateMap[CharacterData.character_id] = State
  end
  return ChangeList
end

function c_UMG_RealtySystem_Invite_Main:UpdateCharacterAffinityMap()
  self.CharacterAffinityLevelAndStageMap = {}
  for _, CharacterData in pairs(self.CharacterDataList) do
    if self.SMAffinityTips then
      local AffinityLevel = self.SMAffinityTips:GetCharacterAffinityLevelByCharacterUID(CharacterData.inst_id)
      local AffinityStage = self.SMAffinityTips:GetCharacterAffinityStageByCharacterUID(CharacterData.inst_id)
      self.CharacterAffinityLevelAndStageMap[CharacterData.character_id] = self.CharacterAffinityLevelAndStageMap[CharacterData.character_id] or {}
      self.CharacterAffinityLevelAndStageMap[CharacterData.character_id].Level = AffinityLevel
      self.CharacterAffinityLevelAndStageMap[CharacterData.character_id].Stage = AffinityStage
    end
  end
end

function c_UMG_RealtySystem_Invite_Main:OnCharacterItemInit(DelegateID, Index, Widget)
  if not Widget or not Widget:IsValid() then
    return
  end
  Widget:PlayAnimation(Widget.Reset)
  Index = Index + 1
  local CharacterData = self.CharacterDataList[Index]
  if not CharacterData then
    return
  end
  if self.BindCharacterClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindCharacterClick[Index])
    self.BindCharacterClick[Index] = nil
  end
  self.BindCharacterClick[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickCharacter, Index, Widget)
  local HeadIconPath = CharacterData:GetCardIcon()
  if HeadIconPath then
    self.IconLoader:LoadIcon(HeadIconPath, self, self.OnLoadIcon, Widget.ItemContent.Img_Item)
  end
  local BgImgPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, tonumber(CharacterData.Rare_Type))
  if BgImgPath then
    self.IconLoader:LoadIcon(BgImgPath, self, self.OnLoadIcon, Widget.ItemContent.Img_Bg_Quality)
  end
  Widget:WBPSetSelect(self.CurCharacterIdx == Index)
  Widget.Slot_CornerGroup:SetActiveByTag("CharacterRealtySystem")
  local CornerWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
  if CornerWidget then
    local ElementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, CharacterData.Element_Type)
    if ElementInfo and ElementInfo.ElementIconColor then
      self.IconLoader:LoadIcon(ElementInfo.ElementIconColor, self, self.OnLoadIcon, CornerWidget.Img_Attribute)
    end
  end
  self:RefreshCharacterItemState(Widget, CharacterData)
  local AffinityData = self.CharacterAffinityLevelAndStageMap[CharacterData.character_id]
  if AffinityData then
    local RichTextImgKey = self.ParentSubModule.SubModuleConfig.AffinityStage2RichText[AffinityData.Stage] or ""
    if "" ~= RichTextImgKey then
      RichTextImgKey = string.format("<img id=\"%s\"/>", RichTextImgKey)
    end
    local LevelText = string.format("%s%s%s", RichTextImgKey, _SP.MultiLanguageManager:GetLanguageTransData(1920100081), AffinityData.Level)
    Widget.ItemContent.Txt_Num:SetText(LevelText)
  else
    Widget.ItemContent.Txt_Num:SetText("")
  end
  _SP.UIManager:SetNavigationContextId(Widget, 2, false)
end

function c_UMG_RealtySystem_Invite_Main:OnCharacterItemRelease(DelegateID, Index, Widget)
  Index = Index + 1
  if self.BindCharacterClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindCharacterClick[Index])
    self.BindCharacterClick[Index] = nil
  end
end

function c_UMG_RealtySystem_Invite_Main:OnClickCharacter(DelegateID, Index, Widget)
  if Index == self.CurCharacterIdx then
    return
  end
  local CharacterData = self.CharacterDataList[Index]
  if not CharacterData then
    return
  end
  Widget:WBPSetSelect(true)
  local LastWidget = self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(self.CurCharacterIdx - 1)
  if LastWidget and LastWidget:IsValid() then
    LastWidget:WBPSetSelect(false)
  end
  self.CurCharacterIdx = Index
  self:RefreshCharacterInfo(CharacterData)
  self:RefreshBtnState(CharacterData)
end

function c_UMG_RealtySystem_Invite_Main:RefreshCharacterItemState(Widget, CharacterData)
  local State = self.CharacterStateMap[CharacterData.character_id] or CharacterState.Lock
  Widget.Slot_CornerTag:SetActiveByTag("RealtySystem")
  local CornerWidget = Widget.Slot_CornerTag:GetActiveChildWidget()
  if CornerWidget then
    SetWidgetShow(CornerWidget.Img_Lock, State == CharacterState.Lock)
    SetWidgetShow(CornerWidget.Img_live, State == CharacterState.CurLive or State == CharacterState.OtherLive)
    SetWidgetShow(CornerWidget.Img_Butler_Live, State == CharacterState.CurButler or State == CharacterState.OtherButler)
    SetWidgetShow(CornerWidget.Img_Disable, State == CharacterState.GenderLimit or State == CharacterState.HouseFull)
    local bResident = State == CharacterState.CurButler or State == CharacterState.CurLive
    SetWidgetShow(CornerWidget.Img_Check, bResident)
  end
  local bShowMask = State == CharacterState.OtherButler or State == CharacterState.OtherLive or State == CharacterState.Lock or State == CharacterState.GenderLimit or State == CharacterState.HouseFull
  Widget.Slot_State:SetActiveByTag(bShowMask and "Mask" or "None")
end

function c_UMG_RealtySystem_Invite_Main:RefreshCharacterInfo(CharacterData)
  if not CharacterData then
    return
  end
  self:SetWidgetLuaBindingValue("Text_Title_Text", CharacterData:GetCharacterName())
  self:SetWidgetLuaBindingValue("Text_Grade_Number_Text", "")
  self:SetWidgetLuaBindingValue("Image_IconColor_Visibility", UE.ESlateVisibility.Collapsed)
  local AffinityData = self.CharacterAffinityLevelAndStageMap[CharacterData.character_id]
  if AffinityData then
    self:SetWidgetLuaBindingValue("Text_Grade_Number_Text", AffinityData.Level)
    local BgImgPath = self.ParentSubModule.SubModuleConfig.AffinityStageIcons[AffinityData.Stage]
    if BgImgPath then
      self:SetWidgetLuaBindingValue("Image_IconColor_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self.IconLoader:LoadIcon(BgImgPath, self, self.OnLoadIcon, "Image_IconColor_SetBrushFromTexture")
    end
  end
  if self.SMHomestead then
    local HomesteadGuestSystem = self.SMHomestead:GetHomesteadGuestSystem()
    if HomesteadGuestSystem then
      HomesteadGuestSystem:StartInvitationGuest(CharacterData.character_id)
    end
  end
  self.WidgetBP:PlayAnimation(self.WidgetBP.Right_Switch_In)
end

function c_UMG_RealtySystem_Invite_Main:RefreshBtnState(CharacterData)
  if not CharacterData then
    return
  end
  local State = self.CharacterStateMap[CharacterData.character_id] or CharacterState.Lock
  local Index = 2
  if State == CharacterState.Free or State == CharacterState.OtherButler or State == CharacterState.OtherLive then
    Index = 0
  elseif State == CharacterState.CurButler or State == CharacterState.CurLive then
    Index = 1
  end
  if self.WidgetBinding.Sw_Btn_ActiveWidgetIndex ~= Index then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Btn_In)
  end
  self:SetWidgetLuaBindingValue("Sw_Btn_ActiveWidgetIndex", Index)
  self:SetWidgetLuaBindingValue("Btn_Set_Visibility", State == CharacterState.CurLive and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  if State == CharacterState.HouseFull then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_LimitedText_Text_Limited_Text", 1925100036)
  elseif State == CharacterState.GenderLimit then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_LimitedText_Text_Limited_Text", 1925100037)
  elseif State == CharacterState.Lock then
    local str = _SP.MultiLanguageManager:TryGetLocalizedText(1925100035, nil, self.SMHB:GetHouseResidentAffinityLevelByHouseID(self.CurHouseId))
    self:SetWidgetLuaBindingValue("UMG_Common_Btn_LimitedText_Text_Limited_Text", str)
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0 == Index and 0 or 1, false)
  self.WidgetBP.UniFallView_Item:BP_SetSelectedItem(self.CurCharacterIdx - 1)
end

function c_UMG_RealtySystem_Invite_Main:ShowResident(ResidentUIDList)
  ResidentUIDList = ResidentUIDList or self.SMHB:GetHouseResidentCharacterUIDListByHouseID(self.CurHouseId)
  self.ResidentDataList = {}
  local HasButler = self.ButlerId and self.ButlerId > 0
  self.ResidentDataList[1] = HasButler and {
    UID = self.ButlerId
  } or {CanInvite = true}
  local TempIdx = 2
  for _, UID in pairs(ResidentUIDList) do
    if UID ~= self.ButlerId then
      self.ResidentDataList[TempIdx] = {UID = UID}
      TempIdx = TempIdx + 1
    end
  end
  local HouseResidentMax = self.SMHB:GetHouseResidentMaxCountByHouseID(self.CurHouseId)
  if HouseResidentMax > #self.ResidentDataList then
    for i = #self.ResidentDataList + 1, HouseResidentMax do
      self.ResidentDataList[i] = {CanInvite = true}
    end
  end
  if #self.ResidentDataList < AvatarItemMax then
    for i = #self.ResidentDataList + 1, AvatarItemMax do
      self.ResidentDataList[i] = {Disable = true}
    end
  end
  self.WidgetBP.UniFallView_Avatar:BP_ResetItems(#self.ResidentDataList)
end

function c_UMG_RealtySystem_Invite_Main:OnAvatarItemInit(DelegateID, Index, Widget)
  if not Widget or not Widget:IsValid() then
    return
  end
  Index = Index + 1
  local Data = self.ResidentDataList[Index]
  if not Data then
    return
  end
  if self.BindAvatarClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindAvatarClick[Index])
    self.BindAvatarClick[Index] = nil
  end
  if Data.Disable then
    SetWidgetShow(Widget.SW_State, false)
    SetWidgetShow(Widget.Img_CannotInvite, true)
    return
  end
  SetWidgetShow(Widget.SW_State, true)
  SetWidgetShow(Widget.Img_CannotInvite, false)
  self.BindAvatarClick[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnClickAvatar, Index, Widget)
  if Data.UID then
    local IsButler = Data.UID == self.ButlerId
    local LastActiveIndex = Widget.SW_State:GetActiveWidgetIndex()
    Widget.SW_State:SetActiveWidgetIndex(IsButler and 2 or 0)
    if 1 == LastActiveIndex or 3 == LastActiveIndex then
      Widget:PlayAnimation(Widget.Switch_In)
    end
    local CharacterData = self.UID2CharacterDataMap[Data.UID]
    if CharacterData then
      local HeadIconPath = CharacterData:GetHeadIcon()
      if HeadIconPath then
        self.IconLoader:LoadIcon(HeadIconPath, self, self.OnLoadIcon_SetMat, 1 == Index and Widget.Img_Avatar_Steward or Widget.Img_Avatar_NotSteward, "BaseColorTexture")
      end
      local BgImgPath = self.ParentSubModule.SubModuleConfig.HeadBgIcons[CharacterData.Rare_Type]
      if BgImgPath then
        self.IconLoader:LoadIcon(BgImgPath, self, self.OnLoadIcon, IsButler and Widget.Img_Bg_Quality_Steward or Widget.Img_Bg_Quality_NotSteward)
      end
    end
  else
    Widget.SW_State:SetActiveWidgetIndex(1 == Index and 3 or 1)
  end
end

function c_UMG_RealtySystem_Invite_Main:OnAvatarItemRelease(DelegateID, Index, Widget)
  Index = Index + 1
  if self.BindAvatarClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindAvatarClick[Index])
    self.BindAvatarClick[Index] = nil
  end
end

function c_UMG_RealtySystem_Invite_Main:OnClickAvatar(DelegateID, Index, Widget)
end

function c_UMG_RealtySystem_Invite_Main:ShowSkill()
  local SkillGroupList = self.SMHB:GetButlerSkillGroupIDListByHouseID(self.CurHouseId)
  local UnlockSkillNum = 0
  self.SkillItemDataList = {}
  for i, SkillGroup in pairs(SkillGroupList) do
    local SkillData = self.SMHB:GetHouseSkillDataBySkillGroup(self.CurHouseId, SkillGroup)
    self.SkillItemDataList[i] = {SkillData = SkillData}
    if SkillData and SkillData.Level > 0 then
      UnlockSkillNum = UnlockSkillNum + 1
    end
  end
  if #self.SkillItemDataList < SkillItemMax then
    for i = #self.SkillItemDataList + 1, SkillItemMax do
      self.SkillItemDataList[i] = {}
    end
  end
  self.WidgetBP.StewardSkills_List.UniFallView_Skill:BP_ResetItems(#self.SkillItemDataList)
  local HasButler = self.ButlerId and self.ButlerId > 0
  self:SetWidgetLuaBindingValue("StewardSkills_List_SW_State_ActiveWidgetIndex", 1)
  self:SetWidgetLuaBindingValue("StewardSkills_List_Text_SkillNum_NotPurchase_Text", #SkillGroupList)
  self:SetWidgetLuaBindingValue("StewardSkills_List_Text_SkillNum_Purchase_Text", string.format("<Highlight>%d</>/%d", UnlockSkillNum, #SkillGroupList))
end

function c_UMG_RealtySystem_Invite_Main:OnSkillItemInit(DelegateID, Index, Widget)
  if not Widget or not Widget:IsValid() then
    return
  end
  Index = Index + 1
  local ItemData = self.SkillItemDataList[Index]
  if self.BindSkillClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindSkillClick[Index])
    self.BindSkillClick[Index] = nil
  end
  if not ItemData or not ItemData.SkillData then
    SetWidgetShow(Widget.Img_NoSkill, true)
    SetWidgetShow(Widget.Panel_Skill, false)
    return
  end
  SetWidgetShow(Widget.Img_NoSkill, false)
  SetWidgetShow(Widget.Panel_Skill, true)
  self.BindSkillClick[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnClickSkill, Index, Widget)
  local SkillData = ItemData.SkillData
  local SkillGroupId = SkillData.SkillGroup
  local HasButler = self.ButlerId and self.ButlerId > 0
  if 0 == SkillData.Level or not HasButler then
    SetWidgetShow(Widget.Panel_SkillLevel, false)
  else
    SetWidgetShow(Widget.Panel_SkillLevel, true)
    local IsMaxLevel = SkillData.Level >= SkillData.LevelCap
    local LevelStr = IsMaxLevel and "Max" or _SP.MultiLanguageManager:TryGetLocalizedText(1920100183, nil, SkillData.Level)
    Widget.Text_Level:SetText(LevelStr)
    Widget.Text_Level:SetColorAndOpacity(Widget.TextColor[IsMaxLevel and 2 or 1])
  end
  SetWidgetShow(Widget.VX_Light_Group, self.SMHB:CanSkillGroupUpgrade(self.CurHouseId, SkillGroupId) and self.SMHB:CheckSkillGroupUngradeCostEnough(SkillGroupId))
  local SkillDisplayConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseInteriorButlerSkillTable, SkillGroupId)
  if SkillDisplayConfig then
    local state = SkillState.Lock
    local IconWidget = Widget.Img_Icon_Lock
    if self.SMHB:IsSkillGroupUnlocked(SkillGroupId) then
      if HasButler then
        state = SkillState.Active
        IconWidget = Widget.Img_Icon_Activated
      else
        state = SkillState.Deactive
        IconWidget = Widget.Img_Icon_NotActivated
      end
    end
    Widget.SW_State:SetActiveWidgetIndex(state - 1)
    self.IconLoader:LoadIcon(SkillDisplayConfig.SkillIcon, self, self.OnLoadIcon, IconWidget)
  end
end

function c_UMG_RealtySystem_Invite_Main:OnSkillItemRelease(DelegateID, Index, Widget)
  Index = Index + 1
  if self.BindSkillClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindSkillClick[Index])
    self.BindSkillClick[Index] = nil
  end
end

function c_UMG_RealtySystem_Invite_Main:OnClickSkill(DelegateID, Index, Widget)
  local Data = self.SkillItemDataList[Index]
  if not Data or not Data.SkillData then
    return
  end
  local SkillData = Data.SkillData
  self.SMHB:OpenButlerSkillUI(nil, SkillData.SkillGroup)
end

function c_UMG_RealtySystem_Invite_Main:InitCamera()
  if not self.SMHomestead then
    return
  end
  local HomesteadGuestSystem = self.SMHomestead:GetHomesteadGuestSystem()
  if HomesteadGuestSystem and not self.bCanmerInit then
    HomesteadGuestSystem:InitInvitationGuestCamera()
    self.bCanmerInit = true
  end
end

function c_UMG_RealtySystem_Invite_Main:ShowButlerModel()
  if not self.SMHomestead then
    return
  end
  local HomesteadGuestSystem = self.SMHomestead:GetHomesteadGuestSystem()
  if HomesteadGuestSystem then
    local HasButler = self.ButlerId and self.ButlerId > 0
    if HasButler then
      local ButlerCharacterId = self.SMHomestead:GetHouseButlerCharacterIDByHouseID(self.CurHouseId)
      HomesteadGuestSystem:StartInvitationGuest(ButlerCharacterId)
    else
      HomesteadGuestSystem:ClearGuestCharacter()
    end
  end
end

function c_UMG_RealtySystem_Invite_Main:TryExit()
  if self.SysHBUI then
    self.SysHBUI:TryExitSystem()
  end
end

function c_UMG_RealtySystem_Invite_Main:BindEvent_Btn_CheckIn_ButtonClickedEvent()
  local CharacterData = self.CharacterDataList[self.CurCharacterIdx]
  if not CharacterData then
    return
  end
  local State = self.CharacterStateMap[CharacterData.character_id]
  if State == CharacterState.Free then
    self:DoCheckIn()
  elseif State == CharacterState.OtherButler or State == CharacterState.OtherLive then
    local Popup = self:GetOtherSubModule("Popup")
    if not Popup then
      _SP.Logger.LogWarn("c_UMG_RealtySystem_Invite_Main:BindEvent_Btn_CheckIn_ButtonClickedEvent Popup is nil")
      return
    end
    local args = {
      title = _SP.MultiLanguageManager:GetLanguageTransData(1010700182),
      content = _SP.MultiLanguageManager:TryGetLocalizedText(1925100038, nil, CharacterData:GetCharacterName()),
      confirmCallBack = self.DoCheckIn,
      cancelCallBack = function()
      end,
      luaObject = self
    }
    Popup:OnOpenDialog(args)
  end
end

function c_UMG_RealtySystem_Invite_Main:BindEvent_Btn_Move_ButtonClickedEvent()
  local CharacterData = self.CharacterDataList[self.CurCharacterIdx]
  if not CharacterData then
    return
  end
  local State = self.CharacterStateMap[CharacterData.character_id]
  if State == CharacterState.CurButler or State == CharacterState.CurLive then
    local Popup = self:GetOtherSubModule("Popup")
    if not Popup then
      _SP.Logger.LogWarn("c_UMG_RealtySystem_Invite_Main:BindEvent_Btn_Move_ButtonClickedEvent Popup is nil")
      return
    end
    local args = {
      title = _SP.MultiLanguageManager:GetLanguageTransData(1010700182),
      content = _SP.MultiLanguageManager:TryGetLocalizedText(1925100263, nil, CharacterData:GetCharacterName()),
      confirmCallBack = self.DoCheckOut,
      cancelCallBack = function()
      end,
      luaObject = self
    }
    Popup:OnOpenDialog(args)
  end
end

function c_UMG_RealtySystem_Invite_Main:BindEvent_Btn_Set_ButtonClickedEvent()
  local CharacterData = self.CharacterDataList[self.CurCharacterIdx]
  if not CharacterData then
    return
  end
  local State = self.CharacterStateMap[CharacterData.character_id]
  if State == CharacterState.CurLive then
    local Popup = self:GetOtherSubModule("Popup")
    if not Popup then
      _SP.Logger.LogWarn("c_UMG_RealtySystem_Invite_Main:BindEvent_Btn_Set_ButtonClickedEvent Popup is nil")
      return
    end
    local ButlerData = self.UID2CharacterDataMap[self.ButlerId or 0]
    local ButlerName = ButlerData and ButlerData:GetCharacterName() or ""
    local args = {
      title = _SP.MultiLanguageManager:GetLanguageTransData(1010700182),
      content = _SP.MultiLanguageManager:TryGetLocalizedText(1925100262, nil, CharacterData:GetCharacterName(), ButlerName),
      confirmCallBack = self.DoSetButler,
      cancelCallBack = function()
      end,
      luaObject = self
    }
    Popup:OnOpenDialog(args)
  end
end

function c_UMG_RealtySystem_Invite_Main:DoCheckIn()
  local CharacterData = self.CharacterDataList[self.CurCharacterIdx]
  if not CharacterData then
    return
  end
  self.ToastMsg = 1925100266
  local ResidentUIDList = self.SMHB:GetHouseResidentCharacterUIDListByHouseID(self.CurHouseId)
  ResidentUIDList[#ResidentUIDList + 1] = CharacterData.inst_id
  local HasButler = self.ButlerId and self.ButlerId > 0
  self.SMHB:RequestHouseInteriorResident(self.CurHouseId, ResidentUIDList, HasButler and self.ButlerId or CharacterData.inst_id)
end

function c_UMG_RealtySystem_Invite_Main:DoCheckOut()
  local CharacterData = self.CharacterDataList[self.CurCharacterIdx]
  if not CharacterData then
    return
  end
  self.ToastMsg = 1925100265
  self.ToastParam = {
    CharacterData:GetCharacterName()
  }
  local ResidentUIDList = self.SMHB:GetHouseResidentCharacterUIDListByHouseID(self.CurHouseId)
  local UIDList = {}
  for _, UID in pairs(ResidentUIDList) do
    if UID ~= CharacterData.inst_id then
      UIDList[#UIDList + 1] = UID
    end
  end
  self.SMHB:RequestHouseInteriorResident(self.CurHouseId, UIDList, CharacterData.inst_id == self.ButlerId and 0 or self.ButlerId)
end

function c_UMG_RealtySystem_Invite_Main:DoSetButler()
  local CharacterData = self.CharacterDataList[self.CurCharacterIdx]
  if not CharacterData then
    return
  end
  self.ToastMsg = 1925100264
  local ResidentUIDList = self.SMHB:GetHouseResidentCharacterUIDListByHouseID(self.CurHouseId)
  self.SMHB:RequestHouseInteriorResident(self.CurHouseId, ResidentUIDList, CharacterData.inst_id)
end

function c_UMG_RealtySystem_Invite_Main:OnHouseResident(HouseId, CharacterIdList, ButlerId)
  if not self.CurHouseId or HouseId ~= self.CurHouseId then
    return
  end
  self:ShowToast(self.ToastMsg, table.unpack(self.ToastParam or {}))
  self.ToastMsg, self.ToastParam = nil, nil
  if ButlerId ~= self.ButlerId then
    self.ButlerId = ButlerId
    self:ShowButlerModel()
  end
  self:ShowResident(CharacterIdList)
  local ChangeList = self:UpdateCharacterState()
  for Idx, CharacterData in pairs(self.CharacterDataList) do
    for _, id in pairs(ChangeList) do
      if CharacterData.character_id == id then
        local Widget = self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(Idx - 1)
        if Widget and Widget:IsValid() then
          self:RefreshCharacterItemState(Widget, CharacterData)
        end
        break
      end
    end
  end
  self:RefreshBtnState(self.CharacterDataList[self.CurCharacterIdx])
  self:ShowSkill()
end

function c_UMG_RealtySystem_Invite_Main:OnLoadIcon(Img, Widget)
  if not Img or not Widget then
    return
  end
  if type(Widget) == "string" then
    self:SetWidgetLuaBindingValue(Widget, Img)
  elseif Widget:IsValid() and Widget.SetBrushFromTexture then
    Widget:SetBrushFromTexture(Img)
  end
end

function c_UMG_RealtySystem_Invite_Main:OnLoadIcon_SetMat(Img, Widget, ParamName)
  if not (Img and Widget and Widget:IsValid()) or not Widget.GetDynamicMaterial then
    return
  end
  local DynamicMaterial = Widget:GetDynamicMaterial()
  if DynamicMaterial then
    DynamicMaterial:SetTextureParameterValue(ParamName, Img)
  end
end

function c_UMG_RealtySystem_Invite_Main:ShowToast(Msg, ...)
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule and Msg then
    PopupModule:ShowToastWidgetByID(Msg, nil, ...)
  end
end

return c_UMG_RealtySystem_Invite_Main
