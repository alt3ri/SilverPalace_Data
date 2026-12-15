local c_UMG_RealtySystem_PrimaryEstate = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_PrimaryEstate:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Name_NP_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Deploying_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_NA_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Lv_NA_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Lv_Assigned_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Upgrade_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_NotPurchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.BlockID = -1
  self.HouseID = nil
  self._activeIndex = 0
  self._upgradeEventHandle = nil
  self._levelUpEventHandle = nil
  self._gradeUpEventHandle = nil
  self.HouseModule = self:GetOtherSubModule("House")
  self.RealtyMainUI = self:GetSubModuleSystem("RealtyMainUI")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("c_UMG_RealtySystem_PrimaryEstate:OnInitialize PlayerDetailDataModule is nil!")
    return
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.AttrUpListHandle = _SP.MakeClass("Module/CommonSubModule/SubModule_RealtySystem/MainInterface/Controller/lt_RealtyAttrUpList").New(self.ViewModel, self, self.WidgetBP.UniFallView_Attr)
  if self.HouseModule and self.HouseModule.SubModuleConfig then
    local HouseEvent = self.HouseModule.SubModuleConfig.HouseEvent
    self._upgradeEventHandle = self.HouseModule:RegisterHouseV2EventNTF(HouseEvent.CanLevelUp, self, self.OnCanLevelUpListChanged)
    self._levelUpEventHandle = self.HouseModule:RegisterHouseV2LevelUpDelegate(self, self.OnHouseV2LevelUp)
    self._gradeUpEventHandle = self.HouseModule:RegisterGradeUpDelegate(self, self.OnHouseGradeUp)
  end
end

function c_UMG_RealtySystem_PrimaryEstate:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.HouseModule and self.HouseModule.SubModuleConfig then
    local HouseEvent = self.HouseModule.SubModuleConfig.HouseEvent
    if nil ~= self._upgradeEventHandle and 0 ~= self._upgradeEventHandle then
      self.HouseModule:UnRegisterHouseV2EventNTF(HouseEvent.CanLevelUp, self._upgradeEventHandle)
      self._upgradeEventHandle = nil
    end
    if nil ~= self._levelUpEventHandle and 0 ~= self._levelUpEventHandle then
      self.HouseModule:UnRegisterHouseV2LevelUpDelegate(self._levelUpEventHandle)
      self._levelUpEventHandle = nil
    end
    if nil ~= self._gradeUpEventHandle and 0 ~= self._gradeUpEventHandle then
      self.HouseModule:UnRegisterGradeUpDelegate(self._gradeUpEventHandle)
      self._gradeUpEventHandle = nil
    end
  end
  if self.AttrUpListHandle then
    self.AttrUpListHandle:OnDestruct()
    self.AttrUpListHandle = nil
  end
end

function c_UMG_RealtySystem_PrimaryEstate:OnShow()
  self:RefreshUI()
end

function c_UMG_RealtySystem_PrimaryEstate:OnHidden()
end

function c_UMG_RealtySystem_PrimaryEstate:OnLoadIcon(Image, Widget, bIsMaterial)
  if Image and Widget then
    if bIsMaterial then
      local Material = Widget:GetDynamicMaterial()
      if Material then
        Material:SetTextureParameterValue("BaseColorTexture", Image)
      end
    else
      Widget:SetBrushFromTexture(Image)
    end
  end
end

function c_UMG_RealtySystem_PrimaryEstate:SetBasicInfo(InfoDict)
  InfoDict = InfoDict or {}
  local BlockID = InfoDict.BlockID
  if not BlockID then
    return
  end
  self.BlockID = BlockID
  self.BlockData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseBlock, self.BlockID)
  if InfoDict.ByClick == true then
    self.RealtyMainUI:SetBlockControllerID(BlockID, self.ControllerID)
  end
end

function c_UMG_RealtySystem_PrimaryEstate:RefreshUI()
  local ActiveIndex = 0
  local Len = 0
  self.HouseID = nil
  _SP.Logger.LogFormat("c_UMG_RealtySystem_PrimaryEstate >>> RefreshUI >>> BlockID:%s", self.BlockID)
  if self.BlockID > 0 then
    local BlockData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseBlock, self.BlockID)
    if BlockData then
      local HouseID = BlockData.HouseGroup[1]
      self.HouseID = HouseID
      local HouseInfo = self.RealtyMainUI:GetHouseInfoByID(HouseID)
      local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID)
      if HouseV2Data and HouseInfo then
        local DispatchInfo = self.HouseModule:GatAllDispatchInfoConst()[HouseID] or {}
        local bIsDispatch = DispatchInfo.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching or DispatchInfo.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Reward
        ActiveIndex = self.RealtyMainUI:GetDynamicHouseIconActiveIndex(_SP.DataManager.DataEnumTypeConfig.HouseType.Central, DispatchInfo.DispatchState, HouseV2Data.State)
        if self.AttrUpListHandle then
          Len = self.AttrUpListHandle:RefreshUI(self.BlockID) or 0
        end
        self:SetWidgetLuaBindingValue("Text_Name_NP_Text", HouseInfo.BusinessName)
        self:SetWidgetLuaBindingValue("Text_Name_NA_Text", HouseInfo.BusinessName)
        self:SetWidgetLuaBindingValue("Text_Name_Deploying_Text", HouseInfo.BusinessName)
        self:SetWidgetLuaBindingLocalizedText("Text_Lv_NA_Text", 1920100197, nil, HouseV2Data.Level)
        self:SetWidgetLuaBindingLocalizedText("Text_Lv_Assigned_Text", 1920100197, nil, HouseV2Data.Level)
        if bIsDispatch then
          self:CreateCardIcon(DispatchInfo)
        end
      end
      _SP.Logger.LogFormat("c_UMG_RealtySystem_PrimaryEstate >>> RefreshUI >>> \230\160\184\229\191\131\230\136\191\228\186\167%s \230\168\170\229\157\144\230\160\135:%s, \231\186\181\229\157\144\230\160\135:%s", HouseID, BlockData.Block2DPos[1], BlockData.Block2DPos[2])
      local BPSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP)
      if BPSlot then
        BPSlot:SetAutoSize(true)
        BPSlot:SetPosition(UE.FVector2D(BlockData.Block2DPos[1], BlockData.Block2DPos[2]))
        BPSlot:SetAlignment(UE.FVector2D(0.5, 0.5))
      end
    end
  end
  self._activeIndex = ActiveIndex
  self:SetWidgetLuaBindingValue("WidgetSwitcher_ActiveWidgetIndex", ActiveIndex)
  self:SetWidgetLuaBindingValue("List_NotPurchased_Visibility", Len > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP:SetVisibility(self.BlockID and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:_RefreshUpgrade()
end

function c_UMG_RealtySystem_PrimaryEstate:CreateCardIcon(HouseDispatchInfo)
  local DispatchedCharacterList = HouseDispatchInfo.DispatchedCharacterList
  if not DispatchedCharacterList then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_PrimaryEstate:CreateCardIcon DispatchedCharacterList is nil! \230\180\190\233\129\163\232\167\146\232\137\178\229\136\151\232\161\168\228\184\186nil")
    return
  end
  local CharacterInstID = DispatchedCharacterList[1]
  if not CharacterInstID then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_PrimaryEstate:CreateCardIcon CharacterInstID is nil! Index:1")
    return
  end
  local CardIconPath = self:GetCardIconPath(CharacterInstID)
  if CardIconPath then
    self.IconLoader:LoadIcon(CardIconPath, self, self.OnLoadIcon, self.WidgetBP.Icon_Clerk)
  end
end

function c_UMG_RealtySystem_PrimaryEstate:GetCardIconPath(CharacterInstID)
  local CardIconPath
  local CharacterDataSource = _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Server
  if self.PlayerDetailDataModule then
    local CharacterBaseData = self.PlayerDetailDataModule:GetCharacterData(CharacterInstID, CharacterDataSource)
    if not CharacterBaseData then
      _SP.Logger.LogWarn("c_UMG_RealtySystem_PrimaryEstate:GetCardIconPath CharacterBaseData is nil CharacterInstID:%s", CharacterInstID)
    else
      CardIconPath = self.PlayerDetailDataModule:GetCharacterCardIcon(CharacterInstID)
    end
  end
  return CardIconPath
end

function c_UMG_RealtySystem_PrimaryEstate:BindEvent_Btn_Click_OnClicked()
  local GSDMod = self:GetOtherSubModule("GameplaySystemDispatcher")
  if GSDMod and GSDMod:CheckIsExclusivityStartedAndQueue("c_UMG_RealtySystem_PrimaryEstate") then
    return
  end
  local BlockData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseBlock, self.BlockID)
  self.HouseModule:SetNotNeedTransition(true)
  if BlockData then
    _SP.SystemFunctionController:SwitchDependentGroup("RealtySystemDetailUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "RealtySystemDetailUI", {
      ZoneID = BlockData.ZoneID,
      BlockID = self.BlockID
    })
  end
end

function c_UMG_RealtySystem_PrimaryEstate:BindEvent_Btn_Click_OnHovered()
  if self.BlockData then
    local HouseID = self.BlockData.HouseGroup[1]
    local HouseInfo = self.RealtyMainUI:GetHouseInfoByID(HouseID) or {}
    _SP.Logger.LogFormat("c_UMG_RealtySystem_PrimaryEstate BindEvent_Btn_Click_OnHovered \230\136\191\228\186\167ID:%s, \229\156\176\228\186\167\229\155\190\230\160\135:%s, \230\149\180\228\189\147\230\130\172\229\129\156\231\138\182\230\128\129:%s, \230\140\137\233\146\174\230\130\172\229\129\156\231\138\182\230\128\129:%s", HouseID, HouseInfo.FullShopAddressSub, self.WidgetBP:IsHovered(), self.WidgetBP.Btn_Click:IsHovered())
  end
end

function c_UMG_RealtySystem_PrimaryEstate:BindEvent_Btn_Click_OnUnhovered()
  if self.BlockData then
    local HouseID = self.BlockData.HouseGroup[1]
    local HouseInfo = self.RealtyMainUI:GetHouseInfoByID(HouseID) or {}
    _SP.Logger.LogFormat("c_UMG_RealtySystem_PrimaryEstate BindEvent_Btn_Click_OnUnhovered \230\136\191\228\186\167ID:%s, \229\156\176\228\186\167\229\155\190\230\160\135:%s, \230\149\180\228\189\147\230\130\172\229\129\156\231\138\182\230\128\129:%s, \230\140\137\233\146\174\230\130\172\229\129\156\231\138\182\230\128\129:%s", HouseID, HouseInfo.FullShopAddressSub, self.WidgetBP:IsHovered(), self.WidgetBP.Btn_Click:IsHovered())
  end
end

function c_UMG_RealtySystem_PrimaryEstate:_RefreshUpgrade()
  if not self.BlockID or self.BlockID <= 0 then
    self:SetWidgetLuaBindingValue("Upgrade_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  if self._bGMNode then
    self:SetWidgetLuaBindingValue("Upgrade_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  if not self.HouseID then
    self:SetWidgetLuaBindingValue("Upgrade_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local NotAssigned = self.RealtyMainUI and self.RealtyMainUI.SubModuleConfig and self.RealtyMainUI.SubModuleConfig.BottomCentralState and self.RealtyMainUI.SubModuleConfig.BottomCentralState.NotAssigned
  if self._activeIndex ~= NotAssigned then
    self:SetWidgetLuaBindingValue("Upgrade_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local canUp = self.HouseModule:CanHouseLevelUp(self.HouseID)
  self:SetWidgetLuaBindingValue("Upgrade_Visibility", canUp and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_PrimaryEstate:OnCanLevelUpListChanged(HouseIDList)
  self:_RefreshUpgrade()
end

function c_UMG_RealtySystem_PrimaryEstate:OnHouseV2LevelUp(HouseID, NewLevel)
  if HouseID ~= self.HouseID then
    return
  end
  self:_RefreshUpgrade()
end

function c_UMG_RealtySystem_PrimaryEstate:OnHouseGradeUp(NewGrade, OldGrade)
  self:_RefreshUpgrade()
end

return c_UMG_RealtySystem_PrimaryEstate
