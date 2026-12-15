local c_UMG_AffinityUI_SetUp_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local FloorText = {
  [1] = 1951000206,
  [2] = 1951000207,
  [3] = 1951000208
}

function c_UMG_AffinityUI_SetUp_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SlotItem_1_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SlotItem_1_Text_PointName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SlotItem_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SlotItem_2_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SlotItem_2_Text_PointName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SlotItem_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SlotItem_3_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SlotItem_3_Text_PointName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SlotItem_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SlotItem_4_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SlotItem_4_Text_PointName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SlotItem_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SlotItem_5_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SlotItem_5_Text_PointName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SlotItem_5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_TopContent_Image_Banner_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_TopContent_RTB_Address_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_TopContent_Image_HeadIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_TopContent_RTB_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Map_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Comfirm_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Tab_Switch_Key_L_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Tab_Switch_Key_R_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Comfirm_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.AffinityModule = self:GetOtherSubModule("Affinity")
  self.AffinityUISys = self.ParentSubModule:GetSubModuleSystem("AffinityMainUI")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.SlotRedDotRegIDs = {}
  self.FloorRedDotRegIDs = {}
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_SetUp_Main : PlayerDetailDataModule is nil")
    return
  end
  self.PlayerDetailDataModule = PlayerDetailDataModule
  self.PlayerDetailSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.PlayerDetailSystem then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_SetUp_Main : PlayerDetailSystem is nil")
    return
  end
  self:InitDataAsset()
  self.ECallSource = {SelectPos = 1, UpdateSlotDetail = 2}
  self.TabClickBind = {}
  self.ItemClickBind = {}
  self.ReduceClickBind = {}
  self.ItemInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_CharacterList.UniFallView_Item.BP_OnEntryInitialized, self, self.OnItemEntryInitialized)
  self.ItemReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_CharacterList.UniFallView_Item.BP_OnEntryReleased, self, self.OnItemEntryReleased)
  self.ItemInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_CharacterList.UniFallView_Item.BP_OnListInitFinished, self, self.OnItemEntryInitFinished)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Tab_Switch_Key_L_Txt_Key_Text", 1000001007)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Tab_Switch_Key_R_Txt_Key_Text", 1000001008)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_Text", 1000001026)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1951000001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1951000005)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingValue("SlotItem_1_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("SlotItem_2_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("SlotItem_3_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("SlotItem_4_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("SlotItem_5_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("SlotItem_1_WidgetSwitcher_State_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingValue("SlotItem_2_WidgetSwitcher_State_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingValue("SlotItem_3_WidgetSwitcher_State_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingValue("SlotItem_4_WidgetSwitcher_State_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingValue("SlotItem_5_WidgetSwitcher_State_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingLocalizedText("Btn_Comfirm_Key_Console_Txt_Key_Text", 1000001004)
end

function c_UMG_AffinityUI_SetUp_Main:OnUnInitialize()
  if self.IconLoad then
    self.IconLoad:UnInitializeIconLoader()
    self.IconLoad = nil
  end
  for k, v in pairs(self.TabClickBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.TabClickBind = nil
  if self.ItemInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemInitHandle)
    self.ItemInitHandle = nil
  end
  if self.ItemReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemReleasedHandle)
    self.ItemReleasedHandle = nil
  end
  if self.ItemInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemInitFinishedHandle)
    self.ItemInitFinishedHandle = nil
  end
  self:UnRegisterAllSlotRedDot()
  self:UnRegisterAllFloorRedDot()
end

function c_UMG_AffinityUI_SetUp_Main:InitIndex()
  self.InitSelectCharacterID = self.AffinityUISys:GetAssistantCharacterID()
  self.NowPosID = -1
  local PosDetail = self.AffinityModule:GetAssistantNPCDataMap()
  self.NowPosDetail = {}
  for PosID, Info in pairs(PosDetail) do
    if self.FloorTable[PosID] and not self.FloorTable[PosID].Temporary then
      self.NowPosDetail[PosID] = Info
    end
  end
  for PosID, Info in pairs(self.NowPosDetail) do
    if Info.CharacterID == self.InitSelectCharacterID then
      self.NowPosID = PosID
      self.InitSelectCharacterID = -1
      break
    end
  end
  if self.NowPosID < 0 then
    local AllSlotNum = #self.FloorTable
    local UsingSlotNum = _SP.SPUtil.CountTableNum(self.NowPosDetail)
    if AllSlotNum > UsingSlotNum then
      for PosID, Info in ipairs(self.FloorTable) do
        if self.NowPosDetail[PosID] == nil then
          self.NowPosID = PosID
          break
        end
      end
    elseif AllSlotNum == UsingSlotNum then
      self.NowPosID = self.FloorTable[1].ID
    else
      self.NowPosID = 1
      _SP.Logger.LogWarn("c_UMG_AffinityUI_SetUp_Main: InitIndex is Error")
    end
  end
  self.NowItem = nil
  self.CacheRegisterIndex = nil
  self.NowFloor = self.FloorTable[self.NowPosID].Floor
end

function c_UMG_AffinityUI_SetUp_Main:InitCommonTop()
  self.CommonTop = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top)
  if not self.CommonTop then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_SetUp_Main:OnInitialize CommonTop is nil")
  end
  if self.CommonTop then
    self.CommonTop:BindCloseBtnClick(self, self.BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent)
  end
end

function c_UMG_AffinityUI_SetUp_Main:OnShow()
  self:InitCommonTop()
  self:InitIndex()
  self:UpdateMainPanel()
  self:SwitchFloor(true)
  self:UpdateSlotState(false)
  self:ResortCharacterList(self.ECallSource.UpdateSlotDetail)
  self:UpdateBtnText()
  self:InitFillList()
  self.RecvAssignAssistantHandle = self.AffinityModule:RegisterOnPostRecvAssignAssistantResult(self, self.OnPostRecvAssignAssistantResult)
  local TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if TopInfoController then
    TopInfoController:SetFeatureKey("AffinityAssistantSetUp")
    TopInfoController:SetWidgetLuaBindingLocalizedText("Key_Console_WBPText", 1000001026)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 3)
  else
    _SP.Logger.LogError("c_UMG_AffinityUI_SetUp_Main:OnShow TopInfoController is nil")
  end
  local TravelIconPath = "/Game/UI/Common/Atlas/Icon/AffinityUI/Icon/T_AffinityUI_Icon_Invite.T_AffinityUI_Icon_Invite"
  if not self.IconLoad then
    return
  end
  self.IconLoad:LoadIcon(TravelIconPath, self, self.OnLoadTopTitleIcon)
end

function c_UMG_AffinityUI_SetUp_Main:OnHidden()
  if self.CommonTop then
    self.CommonTop:UnBindCloseBtnClick()
  end
  self.AffinityModule:UnRegisterOnPostRecvAssignAssistantResult(self.RecvAssignAssistantHandle)
  self.RecvAssignAssistantHandle = nil
  for k, v in pairs(self.ItemClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.ItemClickBind = {}
  for k, v in pairs(self.ReduceClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.ReduceClickBind = {}
end

function c_UMG_AffinityUI_SetUp_Main:InitDataAsset()
  self.IconLoad = _SP.UIManager:CreateIconLoader(self.WidgetName)
  local FloorTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityAssistantPos)
  if nil == FloorTable then
    _SP.Logger.LogCfgError("P_AffinityAssistantPos", nil, nil, "c_UMG_AffinityUI_SetUp_Main:InitDataAsset() FloorTable Is nil")
    return
  end
  self.FloorTable = {}
  for k, Info in pairs(FloorTable) do
    if Info and Info.Temporary == false then
      table.insert(self.FloorTable, Info)
    end
  end
  table.sort(self.FloorTable, self.SortSlotIndex)
  self.FloorGroupTbl = {}
  self.PathList = {}
  for k, v in pairs(self.FloorTable) do
    local TempPath = "/Game/UI/Common/Atlas/Icon/AffinityUI/Map/AffinityUI_Img_Map_3.AffinityUI_Img_Map_3"
    table.insert(self.PathList, TempPath)
    if not self.FloorGroupTbl[v.Floor] then
      self.FloorGroupTbl[v.Floor] = {}
    end
    table.insert(self.FloorGroupTbl[v.Floor], v)
  end
  for k, Tbl in pairs(self.FloorGroupTbl) do
    table.sort(Tbl, self.SortSlotIndex)
  end
  self.CharacterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  if self.CharacterTable then
    for k, v in pairs(self.CharacterTable) do
      if self.AffinityModule:IsAffinitySupported(k) and (nil == self.PlayerDetailSystem or nil ~= self.PlayerDetailSystem:GetCharacterDataByTID(k, true)) then
        table.insert(self.PathList, self.PlayerDetailDataModule:GetCharacterHeadIcon(k))
      end
    end
  end
  self.ElementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable)
  if self.ElementTable then
    for k, v in pairs(self.ElementTable) do
      local Path = v.ElementIconColor
      table.insert(self.PathList, Path)
    end
  end
  self.FloorPathTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityAssistantFloorPath)
  if self.FloorPathTable then
    for k, v in pairs(self.FloorPathTable) do
      table.insert(self.PathList, v.Path)
    end
  end
  self.IconLoad:LoadIconList(self.PathList, self, self.OnAssetLoadedFinished)
end

function c_UMG_AffinityUI_SetUp_Main.SortSlotIndex(A, B)
  return A.ID < B.ID
end

function c_UMG_AffinityUI_SetUp_Main:OnAssetLoadedFinished(DelegateID)
  _SP.Logger.LogWithGFrameNumber("c_UMG_AffinityUI_SetUp_Main:OnAssetLoadedFinished()")
end

function c_UMG_AffinityUI_SetUp_Main:LoadElementIcon(Texture, Index)
  local Widget = self.WidgetBP.UMG_CharacterList.UniFallView_Item:GetEntryWidgetFromItem(Index - 1)
  if not Texture or not Widget then
    return
  end
  local FinalWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
  if FinalWidget then
    FinalWidget.Img_Attribute:SetBrushFromTexture(Texture)
  end
end

function c_UMG_AffinityUI_SetUp_Main:SetTextureAsset(Texture, VMName)
  if not Texture then
    return
  end
  self:SetWidgetLuaBindingValue(VMName, Texture)
end

function c_UMG_AffinityUI_SetUp_Main:SetMaterialParam(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  local Material = Widget:GetDynamicMaterial()
  if Material then
    Material:SetTextureParameterValue("BaseTexture", Texture)
  end
end

function c_UMG_AffinityUI_SetUp_Main:OnPostRecvAssignAssistantResult()
  self:_ReportAssistantSetDiff()
  self:UpdateSlotDetail()
end

function c_UMG_AffinityUI_SetUp_Main:_ReportAssistantSetDiff()
  local OldPosDetail = self.NowPosDetail or {}
  local NewPosDetailRaw = self.AffinityModule:GetAssistantNPCDataMap()
  local NewPosDetail = {}
  for PosID, Info in pairs(NewPosDetailRaw) do
    if self.FloorTable[PosID] and not self.FloorTable[PosID].Temporary then
      NewPosDetail[PosID] = Info
    end
  end
  local AllPos = {}
  for PosID in pairs(OldPosDetail) do
    AllPos[PosID] = true
  end
  for PosID in pairs(NewPosDetail) do
    AllPos[PosID] = true
  end
  for PosID in pairs(AllPos) do
    local BeforeID = OldPosDetail[PosID] and OldPosDetail[PosID].CharacterID or 0
    local AfterID = NewPosDetail[PosID] and NewPosDetail[PosID].CharacterID or 0
    if BeforeID ~= AfterID then
      self.AffinityModule:TrackDataReport_Affinity_Set({
        place_id = tostring(PosID),
        fav_character_id_before = BeforeID,
        fav_character_id = AfterID
      })
    end
  end
end

function c_UMG_AffinityUI_SetUp_Main:UpdateSlotDetail()
  if self.ToastID and self.ToastID > 0 then
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(self.ToastID)
    self.ToastID = -1
  end
  local PosDetail = self.AffinityModule:GetAssistantNPCDataMap()
  self.NowPosDetail = {}
  for PosID, Info in pairs(PosDetail) do
    if self.FloorTable[PosID] and not self.FloorTable[PosID].Temporary then
      self.NowPosDetail[PosID] = Info
    end
  end
  self.CharacterInPos = {}
  for k, v in pairs(self.NowPosDetail) do
    self.CharacterInPos[v.CharacterID] = true
  end
  self:UpdateSlotState(false)
  self:ResortCharacterList(self.ECallSource.UpdateSlotDetail)
  for Index, Info in pairs(self.CharacterList) do
    local Widget = self.WidgetBP.UMG_CharacterList.UniFallView_Item:GetEntryWidgetFromItem(Index - 1)
    if Widget then
      local bIsEmpty, bIsRegister, bIsSet = self:GetNowState(Index)
      Widget.Slot_Reduce:SetActiveByTag("Reduce")
      Widget.Slot_Marked:SetActiveByTag("Register")
      if bIsRegister then
        Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
      if bIsSet then
        Widget.Slot_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        Widget.Slot_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
  self:UpdateMainPanel()
end

function c_UMG_AffinityUI_SetUp_Main:SlotIndex2PosID(SlotID)
  local Floor = self.FloorTable[self.NowPosID].Floor
  return self.FloorGroupTbl[Floor][SlotID].ID
end

function c_UMG_AffinityUI_SetUp_Main:PosID2SlotIndex(PosID)
  local Floor = self.FloorTable[PosID].Floor
  local SlotIndex = 1
  for k, v in pairs(self.FloorGroupTbl[Floor]) do
    if v.ID == PosID then
      SlotIndex = k
    end
  end
  return SlotIndex
end

function c_UMG_AffinityUI_SetUp_Main:SelectPos(NewPosID)
  if self.NowPosID == NewPosID then
    return
  end
  self.NowItem = 1
  self.CacheRegisterIndex = 1
  self.NowPosID = NewPosID
  local Floor = self.FloorTable[self.NowPosID].Floor
  local bIsChangeFloor = Floor ~= self.NowFloor
  self.NowFloor = Floor
  self:UpdateMainPanel()
  if bIsChangeFloor then
    self:SwitchFloor(false)
  end
  self:UpdateSlotState(bIsChangeFloor)
  self:ResortCharacterList(self.ECallSource.SelectPos)
  self:UpdateBtnText()
end

function c_UMG_AffinityUI_SetUp_Main:UpdateMainPanel()
  local PosDetail = self.AffinityModule:GetAssistantNPCDataMap()
  self.NowPosDetail = {}
  for PosID, Info in pairs(PosDetail) do
    if self.FloorTable[PosID] and not self.FloorTable[PosID].Temporary then
      self.NowPosDetail[PosID] = Info
    end
  end
  local Info = self.FloorTable[self.NowPosID]
  self:SetWidgetLuaBindingLocalizedText("UMG_TopContent_RTB_Address_Text", Info.Name)
  local TempPath = "/Game/UI/Common/Atlas/Icon/AffinityUI/Map/" .. Info.Icon .. "." .. Info.Icon
  self.IconLoad:LoadIcon(TempPath, self, self.SetTextureAsset, "UMG_TopContent_Image_Banner_SetBrushFromTexture")
  if self.NowPosDetail[self.NowPosID] then
    local CharacterID = self.NowPosDetail[self.NowPosID].CharacterID
    local CharacterName = self.CharacterTable[CharacterID].Name
    local UniqueID = self.NowPosDetail[self.NowPosID].UniqueID
    local HeadIcon = self.PlayerDetailDataModule:GetCharacterHeadIcon(UniqueID)
    local Path = HeadIcon
    self:SetWidgetLuaBindingLocalizedText("UMG_TopContent_RTB_Tips_Text", 1951000036, _SP.LocalizeUtil.LocalizeMark(0), CharacterName)
    self.IconLoad:LoadIcon(Path, self, self.SetMaterialParam, self.WidgetBP.UMG_TopContent.Image_HeadIcon)
    self:SetWidgetLuaBindingValue("UMG_TopContent_Image_HeadIcon_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingLocalizedText("UMG_TopContent_RTB_Tips_Text", 1951000035)
    self:SetWidgetLuaBindingValue("UMG_TopContent_Image_HeadIcon_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_AffinityUI_SetUp_Main:SwitchFloor(bIsFirst)
  self.WidgetBP:SetSlotPos(self.NowFloor - 1)
  local Path = self.FloorPathTable[self.NowFloor].Path
  self.IconLoad:LoadIcon(Path, self, self.SetTextureAsset, "Img_Map_SetBrushFromTexture")
  if bIsFirst then
    return
  end
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = "Switch_Map",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward,
      RestoreState = false
    }
  }
  self:PlayUserWidgetAnimation(Args)
end

function c_UMG_AffinityUI_SetUp_Main:UpdateSlotState(bChangeFloor)
  local NowSlotIndex = self:PosID2SlotIndex(self.NowPosID)
  local FloorPointNum = #self.FloorGroupTbl[self.NowFloor]
  for Index = 1, 5 do
    local VisVMName = "SlotItem_" .. tostring(Index) .. "_Visibility"
    if Index <= FloorPointNum then
      local PosID = self:SlotIndex2PosID(Index)
      local WSVMName = "SlotItem_" .. tostring(Index) .. "_WidgetSwitcher_State_ActiveWidgetIndex"
      local PointNameVMName = "SlotItem_" .. tostring(Index) .. "_Text_PointName_Text"
      if self.NowPosDetail[PosID] then
        self:SetWidgetLuaBindingValue(WSVMName, 1)
        local CharacterID = self.NowPosDetail[PosID].CharacterID
        local CharacterInstID = self.PlayerDetailDataModule:GetInstIDByCharacterID(CharacterID)
        local HeadIcon = self.PlayerDetailDataModule:GetCharacterHeadIcon(CharacterInstID)
        local Path = HeadIcon
        self.IconLoad:LoadIcon(Path, self, self.SetMaterialParam, self.WidgetBP["SlotItem_" .. tostring(Index)].Image_HeadIcon)
      else
        self:SetWidgetLuaBindingValue(WSVMName, 0)
      end
      self:SetWidgetLuaBindingLocalizedText(PointNameVMName, self.FloorTable[PosID].Name)
      self:SetWidgetLuaBindingValue(VisVMName, UE.ESlateVisibility.SelfHitTestInvisible)
      local Widget = self.WidgetBP["SlotItem_" .. tostring(Index)]
      Widget:SetSelect(Index == NowSlotIndex)
      self:RegisterSlotRedDot(Index, PosID, Widget)
      if bChangeFloor then
        local Args = {
          WidgetBP = Widget,
          AnimationName = "Common_In",
          AnimationParams = {
            PlayMode = UE.EUMGSequencePlayMode.Forward,
            RestoreState = false
          }
        }
        self:PlayUserWidgetAnimation(Args)
      end
    else
      self:SetWidgetLuaBindingValue(VisVMName, UE.ESlateVisibility.Collapsed)
      self:UnRegisterSlotRedDot(Index)
    end
  end
end

function c_UMG_AffinityUI_SetUp_Main:RegisterSlotRedDot(SlotIndex, PosID, Widget)
  self:UnRegisterSlotRedDot(SlotIndex)
  if not self.RedDotUIModule then
    return
  end
  local RedDotWidget = Widget and Widget.UMG_Common_RedDot
  if RedDotWidget and PosID then
    self.SlotRedDotRegIDs[SlotIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_AssistantSlot, RedDotWidget, PosID)
  end
end

function c_UMG_AffinityUI_SetUp_Main:UnRegisterSlotRedDot(SlotIndex)
  if self.RedDotUIModule and self.SlotRedDotRegIDs[SlotIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.SlotRedDotRegIDs[SlotIndex])
    self.SlotRedDotRegIDs[SlotIndex] = nil
  end
end

function c_UMG_AffinityUI_SetUp_Main:UnRegisterAllSlotRedDot()
  if self.RedDotUIModule then
    for _, RegID in pairs(self.SlotRedDotRegIDs) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
    end
  end
  self.SlotRedDotRegIDs = {}
end

function c_UMG_AffinityUI_SetUp_Main:UpdateBtnText()
  local bIsEmpty, bIsRegister, bIsSet = self:GetNowState(self.NowItem)
  if bIsEmpty then
    self:SetWidgetLuaBindingLocalizedText("Btn_Comfirm_WBPText", 1951000037)
  elseif bIsRegister then
    self:SetWidgetLuaBindingLocalizedText("Btn_Comfirm_WBPText", 1951000037)
  else
    self:SetWidgetLuaBindingLocalizedText("Btn_Comfirm_WBPText", 1951000037)
  end
end

function c_UMG_AffinityUI_SetUp_Main:GetNowState(ItemIndex)
  local bIsEmpty = true
  local NowPosInfo = self.NowPosDetail[self.NowPosID]
  if NowPosInfo then
    bIsEmpty = false
  end
  local bIsRegister = self.CacheRegisterIndex == ItemIndex
  local bIsSet = false
  if nil ~= ItemIndex then
    local SelectCharacterID = self.CharacterList[ItemIndex].CharacterID
    bIsSet = self.CharacterInPos[SelectCharacterID] and self.CharacterInPos[SelectCharacterID] or false
    if not bIsEmpty and NowPosInfo.CharacterID == SelectCharacterID then
      bIsSet = false
    end
  end
  return bIsEmpty, bIsRegister, bIsSet
end

function c_UMG_AffinityUI_SetUp_Main:ResortCharacterList(CallSource)
  self.CharacterList = {}
  local TempCharacter = self.AffinityModule:GetAllAffinityDataMap()
  for k, v in pairs(TempCharacter) do
    local curCharacterID = v.CharacterID
    local IsUnlocked = self.AffinityModule:IsCharacterAffinityUnlocked(curCharacterID)
    local IsRevealed = self.AffinityModule:IsCharacterAffinityRevealed(curCharacterID)
    if IsRevealed or IsUnlocked then
      table.insert(self.CharacterList, v)
    end
  end
  self.NowPosAssistantID = -1
  if self.NowPosDetail[self.NowPosID] then
    self.NowPosAssistantID = self.NowPosDetail[self.NowPosID].CharacterID
  end
  self.CharacterInPos = {}
  for k, v in pairs(self.NowPosDetail) do
    self.CharacterInPos[v.CharacterID] = true
  end
  table.sort(self.CharacterList, function(A, B)
    return self:SortCharacterRule(A, B)
  end)
  if CallSource == self.ECallSource.UpdateSlotDetail then
    self.NowItem = self.NowPosAssistantID > 0 and 1 or nil
  end
  if CallSource == self.ECallSource.SelectPos and self.NowPosAssistantID <= 0 then
    self.NowItem = nil
  end
  self.CacheRegisterIndex = self.NowItem
  self.WidgetBP.UMG_CharacterList.UniFallView_Item:BP_ResetItems(#self.CharacterList)
  if 1 == self.NowItem then
    self.WidgetBP.UMG_CharacterList.UniFallView_Item:ScrollToTop()
  end
end

function c_UMG_AffinityUI_SetUp_Main:SortCharacterRule(A, B)
  local isAAssistant = A.CharacterID == self.NowPosAssistantID
  local isBAssistant = B.CharacterID == self.NowPosAssistantID
  if isAAssistant and not isBAssistant then
    return true
  elseif not isAAssistant and isBAssistant then
    return false
  end
  local isAInPos = self.CharacterInPos[A.CharacterID] ~= nil
  local isBInPos = self.CharacterInPos[B.CharacterID] ~= nil
  if isAInPos and not isBInPos then
    return false
  elseif not isAInPos and isBInPos then
    return true
  end
  if A.Level ~= B.Level then
    return A.Level > B.Level
  elseif A.Exp ~= B.Exp then
    return A.Exp > B.Exp
  elseif A.RareType ~= B.RareType then
    return A.RareType > B.RareType
  else
    return A.CharacterID < B.CharacterID
  end
end

function c_UMG_AffinityUI_SetUp_Main:OnItemEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  local CharacterId = self.CharacterList[Index].CharacterID
  local CharacterInstId = self.CharacterList[Index].UniqueID
  local ItemID = self.CharacterTable[CharacterId].ItemID
  local RoleBaseInfo = self.PlayerDetailSystem:GetCharacterBaseInfo(CharacterInstId)
  local ElementType = RoleBaseInfo.Element_Type
  local AffinityData = self.AffinityUISys:GetAffinityCharacterDetailData(CharacterInstId)
  if not AffinityData then
    _SP.Logger.LogError("c_UMG_AffinityUI_SetUp_Main:OnItemEntryInitialized AffinityData is nil. CharacterId : %d", CharacterId)
    return
  end
  local ColorText = self.ParentSubModule.SubModuleConfig.Stage2RichText[math.max(1, AffinityData.Stage)]
  local LevelText = string.format("<img id=\"%s\"/>%s%s", ColorText, _SP.MultiLanguageManager:GetLanguageTransData(1000012134), AffinityData.AffinityLevel)
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, ItemID, LevelText, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
  local IconPath = self.PlayerDetailDataModule:GetCharacterCardIcon(CharacterInstId)
  self.IconLoad:LoadIcon(IconPath, self, self.OnLoadIcon, Widget.ItemContent, "Img_Item")
  local ElementPath = self.ElementTable[ElementType].ElementIconColor
  self.IconLoad:LoadIcon(ElementPath, self, self.LoadElementIcon, Index)
  Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Frame_Marked.Img_Frame:SetRenderOpacity(self.NowItem == Index and 1 or 0)
  local bIsEmpty, bIsRegister, bIsSet = self:GetNowState(Index)
  Widget.Slot_Reduce:SetActiveByTag("Reduce")
  Widget.Slot_Marked:SetActiveByTag("Register")
  if bIsRegister then
    Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if bIsSet then
    Widget.Slot_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Slot_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.ItemClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemClickBind[Index])
  end
  self.ItemClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnItemClick, Index)
  local reduceWidget = Widget.Slot_Reduce:GetActiveChildWidget()
  if reduceWidget then
    if self.ReduceClickBind[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.ReduceClickBind[Index])
    end
    self.ReduceClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(reduceWidget.UMG_Common_Btn_Reduce.Btn_ClickArea.OnClicked, self, self.OnItemClick, Index)
  end
  local CornerGroup = Widget.Slot_CornerGroup:GetActiveChildWidget()
  if CornerGroup then
    CornerGroup.Img_InFormation:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_AffinityUI_SetUp_Main:OnItemEntryReleased(DelegateID, Index, Widget)
  if self.ItemClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemClickBind[Index])
    self.ItemClickBind[Index] = nil
  end
  if self.ReduceClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ReduceClickBind[Index])
    self.ReduceClickBind[Index] = nil
  end
end

function c_UMG_AffinityUI_SetUp_Main:OnItemEntryInitFinished()
  if self.NowItem then
    self.WidgetBP.UMG_CharacterList.UniFallView_Item:BP_SetSelectedItem(self.NowItem - 1)
  end
end

function c_UMG_AffinityUI_SetUp_Main:FindCharacterInAffinitySetupAvatarList(CharacterId)
  if not CharacterId or not self.CharacterList then
    return nil
  end
  for Index, Info in ipairs(self.CharacterList) do
    if Info.CharacterID == CharacterId then
      local AvatarList = self.WidgetBP.UMG_CharacterList.UniFallView_Item
      AvatarList:BP_ScrollItemIntoView(Index - 1)
      local ItemWidget = AvatarList:GetEntryWidgetFromItem(Index - 1)
      if ItemWidget and ItemWidget.Btn_ClickArea then
        return ItemWidget.Btn_ClickArea
      end
      return ItemWidget
    end
  end
  return nil
end

function c_UMG_AffinityUI_SetUp_Main:FindFloorInAffinitySetupTabList(Floor)
  if type(Floor) ~= "number" or Floor < 1 or 0 ~= Floor % 1 then
    return nil
  end
  local ItemWidget = self.WidgetBP.UMG_Common_Tab_Switch.List_Tab:GetItemByIndex(Floor - 1)
  if ItemWidget and ItemWidget.Btn_ClickArea then
    return ItemWidget.Btn_ClickArea
  end
  return ItemWidget
end

function c_UMG_AffinityUI_SetUp_Main:OnItemClick(DelegateID, Index)
  local NewWidget = self.WidgetBP.UMG_CharacterList.UniFallView_Item:GetEntryWidgetFromItem(Index - 1)
  if not NewWidget then
    return
  end
  if self.NowItem == Index then
    if self.CacheRegisterIndex == Index then
      NewWidget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.CacheRegisterIndex = nil
    else
      if self.CacheRegisterIndex then
        local OldWidget = self.WidgetBP.UMG_CharacterList.UniFallView_Item:GetEntryWidgetFromItem(self.CacheRegisterIndex - 1)
        if OldWidget then
          OldWidget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
      end
      self.CacheRegisterIndex = Index
      NewWidget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    NewWidget.Frame_Marked:PlayAnimationReverse(NewWidget.Frame_Marked.Marked)
    self.NowItem = nil
    self.CacheRegisterIndex = nil
  else
    local OldWidget = self.WidgetBP.UMG_CharacterList.UniFallView_Item:GetEntryWidgetFromItem((self.NowItem or 0) - 1)
    if OldWidget then
      OldWidget.Frame_Marked:PlayAnimationReverse(OldWidget.Frame_Marked.Marked)
      OldWidget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    NewWidget.Frame_Marked:PlayAnimation(NewWidget.Frame_Marked.Marked)
    NewWidget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.NowItem = Index
    self.CacheRegisterIndex = Index
  end
  self.WidgetBP.UMG_CharacterList.UniFallView_Item:BP_SetSelectedItem((self.NowItem or 0) - 1)
  self:UpdateBtnText()
end

function c_UMG_AffinityUI_SetUp_Main:InitFillList()
  local num = #self.FloorGroupTbl
  self.WidgetBP.UMG_Common_Tab_Switch.List_Tab:SetItemsNum(num)
  for i = 1, num do
    local widget = self.WidgetBP.UMG_Common_Tab_Switch.List_Tab:GetItemByIndex(i - 1)
    if widget then
      self:OnTabEntryInitialized(i, widget)
    else
      _SP.Logger.LogError("c_UMG_CharacterEquipment_Enchant:InitFillList widget is nil.")
    end
  end
end

function c_UMG_AffinityUI_SetUp_Main:OnTabEntryInitialized(Index, Widget)
  Widget:WBPSetSelect(self.NowFloor == Index)
  local Text = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(FloorText[Index]))
  Widget.Txt_Title:SetText(Text)
  if self.TabClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabClickBind[Index])
  end
  self.TabClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnTabClick, Index)
  self:RegisterFloorRedDot(Index, Widget)
end

function c_UMG_AffinityUI_SetUp_Main:RegisterFloorRedDot(Index, Widget)
  self:UnRegisterFloorRedDot(Index)
  if not self.RedDotUIModule then
    return
  end
  local RedDotWidget = Widget and Widget.UMG_Common_RedDot
  if RedDotWidget then
    self.FloorRedDotRegIDs[Index] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_AssistantFloor, RedDotWidget, Index)
  end
end

function c_UMG_AffinityUI_SetUp_Main:UnRegisterFloorRedDot(Index)
  if self.RedDotUIModule and self.FloorRedDotRegIDs[Index] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.FloorRedDotRegIDs[Index])
    self.FloorRedDotRegIDs[Index] = nil
  end
end

function c_UMG_AffinityUI_SetUp_Main:UnRegisterAllFloorRedDot()
  if self.RedDotUIModule then
    for _, RegID in pairs(self.FloorRedDotRegIDs) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
    end
  end
  self.FloorRedDotRegIDs = {}
end

function c_UMG_AffinityUI_SetUp_Main:OnTabEntryReleased(DelegateID, Index, Widget)
  if self.TabClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabClickBind[Index])
    self.TabClickBind[Index] = nil
  end
  self:UnRegisterFloorRedDot(Index)
end

function c_UMG_AffinityUI_SetUp_Main:OnTabClick(DelegateID, Index)
  local OldWidget = self.WidgetBP.UMG_Common_Tab_Switch.List_Tab:GetItemByIndex(self.NowFloor - 1)
  if OldWidget then
    OldWidget:WBPSetSelect(false)
  end
  local NewWidget = self.WidgetBP.UMG_Common_Tab_Switch.List_Tab:GetItemByIndex(Index - 1)
  if NewWidget then
    NewWidget:WBPSetSelect(true)
  end
  local Info = self.FloorGroupTbl[Index][1]
  self:SelectPos(Info.ID)
end

function c_UMG_AffinityUI_SetUp_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.AffinityUISys:CloseSetAssistant()
end

function c_UMG_AffinityUI_SetUp_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_AffinityUI_SetUp_Main:BindEvent_Btn_Comfirm_ButtonClickedEvent()
  local bIsEmpty = self.NowPosDetail[self.NowPosID] == nil
  local bIsRegister = nil ~= self.CacheRegisterIndex
  local RegisterCharacterID = nil ~= self.CacheRegisterIndex and self.CharacterList[self.CacheRegisterIndex].CharacterID or 0
  local RegisterCharacterUniqID = nil ~= self.CacheRegisterIndex and self.CharacterList[self.CacheRegisterIndex].UniqueID or 0
  if bIsEmpty then
    if 0 ~= RegisterCharacterID then
      if self.CharacterInPos[RegisterCharacterID] then
        self:OpenSecondConfirmPopup()
      else
        self.ToastID = 1951000043
        self.AffinityUISys:TryAssignAssistant(RegisterCharacterUniqID, self.NowPosID)
      end
    end
  elseif not bIsRegister then
    self.ToastID = 1951000042
    self.AffinityUISys:TryAssignAssistant(self.NowPosDetail[self.NowPosID].UniqueID, 0)
  elseif self.CharacterInPos[RegisterCharacterID] then
    if self.NowPosDetail[self.NowPosID].CharacterID ~= RegisterCharacterID then
      self:OpenSecondConfirmPopup()
    end
  else
    self.ToastID = 1951000043
    self.AffinityUISys:TryAssignAssistant(RegisterCharacterUniqID, self.NowPosID)
  end
end

function c_UMG_AffinityUI_SetUp_Main:OpenSecondConfirmPopup()
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_SetUp_Main:OpenSecondConfirmPopup PopupModule is nil")
    return
  end
  local RegisterInfo = self.CharacterList[self.CacheRegisterIndex] or {}
  local RegisterUniqueID = RegisterInfo.UniqueID
  local CharacterID = RegisterInfo.CharacterID or -1
  local CharacterInfo = self.CharacterTable and self.CharacterTable[CharacterID] or {}
  local CharacterName = CharacterInfo.Name
  local OldPosID = 1
  for k, v in pairs(self.NowPosDetail) do
    if v.CharacterID == CharacterID then
      OldPosID = v.PositionID
      break
    end
  end
  local CharacterNameText = _SP.MultiLanguageManager:GetLanguageTransData(CharacterName)
  local OldPosName = _SP.MultiLanguageManager:GetLanguageTransData(self.FloorTable[OldPosID].Name)
  local NewPosName = _SP.MultiLanguageManager:GetLanguageTransData(self.FloorTable[self.NowPosID].Name)
  local Args = {}
  Args.title = _SP.MultiLanguageManager:GetLanguageTransData(1951000027)
  Args.content = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1951000041), CharacterNameText, OldPosName, NewPosName)
  Args.dates = {UniqueID = RegisterUniqueID}
  Args.luaObject = self
  
  function Args.cancelCallBack()
  end
  
  Args.confirmCallBack = self.SecondComfirm
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  PopupSystem:OnOpenDialog(Args)
end

function c_UMG_AffinityUI_SetUp_Main:SecondComfirm(Dates)
  local UniqueID = Dates and Dates.UniqueID
  if not UniqueID then
    _SP.Logger.LogError("c_UMG_AffinityUI_SetUp_Main:SecondComfirm UniqueID is nil")
    return
  end
  self.ToastID = 1951000043
  self.AffinityUISys:TryAssignAssistant(UniqueID, self.NowPosID)
end

function c_UMG_AffinityUI_SetUp_Main:BindEvent_SlotItem_1_Button_Click_OnClicked()
  local NewPosID = self:SlotIndex2PosID(1)
  self:SelectPos(NewPosID)
end

function c_UMG_AffinityUI_SetUp_Main:BindEvent_SlotItem_2_Button_Click_OnClicked()
  local NewPosID = self:SlotIndex2PosID(2)
  self:SelectPos(NewPosID)
end

function c_UMG_AffinityUI_SetUp_Main:BindEvent_SlotItem_3_Button_Click_OnClicked()
  local NewPosID = self:SlotIndex2PosID(3)
  self:SelectPos(NewPosID)
end

function c_UMG_AffinityUI_SetUp_Main:BindEvent_SlotItem_4_Button_Click_OnClicked()
  local NewPosID = self:SlotIndex2PosID(4)
  self:SelectPos(NewPosID)
end

function c_UMG_AffinityUI_SetUp_Main:BindEvent_SlotItem_5_Button_Click_OnClicked()
  local NewPosID = self:SlotIndex2PosID(5)
  self:SelectPos(NewPosID)
end

function c_UMG_AffinityUI_SetUp_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LShoulder_Button then
      self:ProcessGamepadInput(true)
      return true
    elseif UIInputEvent.NavInputKey == UE.EUINavigationInputKey.RShoulder_Button then
      self:ProcessGamepadInput(false)
      return true
    end
  end
  return false
end

function c_UMG_AffinityUI_SetUp_Main:ProcessGamepadInput(IsUp)
  if self.NowFloor and self.FloorGroupTbl[self.NowFloor] then
    local SlotPos_Floor = self.WidgetBP["SlotPos_Floor_" .. self.NowFloor]
    if SlotPos_Floor then
      local FloorPointNum = #self.FloorGroupTbl[self.NowFloor]
      if FloorPointNum > 1 then
        local CacheSlotInfo = {}
        for i = 1, FloorPointNum do
          if not SlotPos_Floor[i] then
            _SP.Logger.LogWarn("c_UMG_AffinityUI_SetUp_Main:ProcessGamepadInput SlotPos_Floor[i] is nil NowPosID:%s NowFloor:%s i:%s", tostring(self.NowPosID), tostring(self.NowFloor), tostring(i))
            return
          end
          table.insert(CacheSlotInfo, {
            PosID = self.FloorGroupTbl[self.NowFloor][i].ID,
            Y = SlotPos_Floor[i].Y
          })
        end
        table.sort(CacheSlotInfo, function(a, b)
          return a.Y < b.Y
        end)
        local TargetSlotIndex
        for i = 1, #CacheSlotInfo do
          if CacheSlotInfo[i].PosID == self.NowPosID then
            if IsUp then
              if 1 == i then
                TargetSlotIndex = self:PosID2SlotIndex(CacheSlotInfo[#CacheSlotInfo].PosID)
                break
              end
              TargetSlotIndex = self:PosID2SlotIndex(CacheSlotInfo[i - 1].PosID)
              break
            end
            if i == #CacheSlotInfo then
              TargetSlotIndex = self:PosID2SlotIndex(CacheSlotInfo[1].PosID)
              break
            end
            TargetSlotIndex = self:PosID2SlotIndex(CacheSlotInfo[i + 1].PosID)
            break
          end
        end
        if not TargetSlotIndex then
          _SP.Logger.LogWarn("c_UMG_AffinityUI_SetUp_Main:ProcessGamepadInput TargetSlotIndex is nil NowPosID:%s NowFloor:%s", tostring(self.NowPosID), tostring(self.NowFloor))
          return
        end
        local SlotItemWidget = self.WidgetBP["SlotItem_" .. tostring(TargetSlotIndex)]
        if SlotItemWidget then
          SlotItemWidget.Button_Click.OnClicked:Broadcast()
        else
          _SP.Logger.LogWarn("c_UMG_AffinityUI_SetUp_Main:ProcessGamepadInput TargetSlotIndex \230\178\161\230\156\137\229\175\185\229\186\148\231\154\132SlotItem NowPosID:%s NowFloor:%s TargetSlotIndex:%s", tostring(self.NowPosID), tostring(self.NowFloor), tostring(TargetSlotIndex))
        end
      end
    end
  end
end

function c_UMG_AffinityUI_SetUp_Main:OnLoadIcon(IconObject, ImgWidget, ImgWidgetIconName)
  if not IconObject then
    return
  end
  if ImgWidget[ImgWidgetIconName] then
    ImgWidget[ImgWidgetIconName]:SetBrushFromTexture(IconObject)
  end
end

function c_UMG_AffinityUI_SetUp_Main:OnLoadTopTitleIcon(Image)
  if Image then
    self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetIcon(Image)
  end
end

return c_UMG_AffinityUI_SetUp_Main
