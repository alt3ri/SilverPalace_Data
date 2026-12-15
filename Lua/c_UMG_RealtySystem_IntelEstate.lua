local c_UMG_RealtySystem_IntelEstate = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_IntelEstate:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Progress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_NP_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Purchased_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_NotPurchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.BlockID = -1
  self.HouseModule = self:GetOtherSubModule("House")
  self.RealtyMainUI = self:GetSubModuleSystem("RealtyMainUI")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("c_UMG_RealtySystem_IntelEstate:OnInitialize PlayerDetailDataModule is nil!")
    return
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.AttrUpListHandle = _SP.MakeClass("Module/CommonSubModule/SubModule_RealtySystem/MainInterface/Controller/lt_RealtyAttrUpList").New(self.ViewModel, self, self.WidgetBP.UniFallView_Attr)
end

function c_UMG_RealtySystem_IntelEstate:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.AttrUpListHandle then
    self.AttrUpListHandle:OnDestruct()
    self.AttrUpListHandle = nil
  end
end

function c_UMG_RealtySystem_IntelEstate:OnShow()
  self:RefreshUI()
  self.OnDispatchChangedDeleID = self.HouseModule:RegisterOnDispatchChanged(self, self.OnDispatchChanged)
end

function c_UMG_RealtySystem_IntelEstate:OnHidden()
  if self.OnDispatchChangedDeleID then
    self.HouseModule:UnRegisterOnDispatchChanged(self.OnDispatchChangedDeleID)
    self.OnDispatchChangedDeleID = nil
  end
end

function c_UMG_RealtySystem_IntelEstate:OnLoadIcon(Image, Widget, bIsMaterial)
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

function c_UMG_RealtySystem_IntelEstate:SetBasicInfo(InfoDict)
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

function c_UMG_RealtySystem_IntelEstate:RefreshUI()
  local ActiveIndex = 0
  local Len = 0
  self.WidgetBP.Icon_Clerk:SetVisibility(UE.ESlateVisibility.Hidden)
  _SP.Logger.LogFormat("c_UMG_RealtySystem_IntelEstate >>> RefreshUI >>> BlockID:%s", self.BlockID)
  if self.BlockID > 0 then
    local BlockData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseBlock, self.BlockID)
    if BlockData then
      local HouseID = BlockData.HouseGroup[1]
      local HouseInfo = self.RealtyMainUI:GetHouseInfoByID(HouseID)
      local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID)
      if HouseV2Data and HouseInfo then
        local DispatchInfo = self.HouseModule:GatAllDispatchInfoConst()[HouseID] or {}
        local DispatchedCharacterList = DispatchInfo.DispatchedCharacterList
        local CharacterInstID = DispatchedCharacterList and DispatchedCharacterList[1]
        local bIsDispatchState = DispatchInfo.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching or DispatchInfo.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Reward
        local bIsDispatch = bIsDispatchState and CharacterInstID and 0 ~= CharacterInstID
        local EffectiveDispatchState = bIsDispatch and DispatchInfo.DispatchState or _SP.CommonEnumType.HouseDispatchTypeEnum.Empty
        ActiveIndex = self.RealtyMainUI:GetDynamicHouseIconActiveIndex(_SP.DataManager.DataEnumTypeConfig.HouseType.Intel, EffectiveDispatchState, HouseV2Data.State)
        if self.AttrUpListHandle then
          Len = self.AttrUpListHandle:RefreshUI(self.BlockID) or 0
        end
        self:SetWidgetLuaBindingValue("Text_Name_NP_Text", HouseInfo.BusinessName)
        self:SetWidgetLuaBindingValue("Text_Name_Purchased_Text", HouseInfo.BusinessName)
        self.WidgetBP.Text_Name_Deploying:SetText(HouseInfo.BusinessName)
        if bIsDispatch then
          self:CreateCardIcon(DispatchInfo)
        end
        local IntelState = self.ParentSubModule.SubModuleConfig.BottomIntelState
        if ActiveIndex == IntelState.NotFound then
          local Cur = self.HouseModule:GetFragmentCount(HouseID)
          local Max = self.HouseModule:GetFragmentLimitNum(HouseID)
          if Max > 0 then
            self:SetWidgetLuaBindingValue("Text_Progress_Text", string.format(self.ParentSubModule.SubModuleConfig.IntelFragmentProgressFormat, Cur, Max))
            local FragMeta = self.HouseModule:GetAllFragmentMetaConst()[HouseID]
            if FragMeta then
              local FragRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseFragment, FragMeta.frag_id)
              if FragRow and FragRow.Itemid then
                local ItemUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemUITable)
                local ItemUIInfo = ItemUITable and ItemUITable[FragRow.Itemid]
                if ItemUIInfo and ItemUIInfo.Icon then
                  self.IconLoader:LoadIcon(ItemUIInfo.Icon, self, self.OnLoadIcon, self.WidgetBP.Icon_Currency)
                end
              end
            end
          else
            self:SetWidgetLuaBindingValue("Text_Progress_Text", "")
          end
        end
      end
      _SP.Logger.LogFormat("c_UMG_RealtySystem_IntelEstate >>> RefreshUI >>> \230\131\133\230\138\165\229\187\186\231\173\145%s \230\168\170\229\157\144\230\160\135:%s, \231\186\181\229\157\144\230\160\135:%s", HouseID, BlockData.Block2DPos[1], BlockData.Block2DPos[2])
      local BPSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP)
      if BPSlot then
        BPSlot:SetAutoSize(true)
        BPSlot:SetPosition(UE.FVector2D(BlockData.Block2DPos[1], BlockData.Block2DPos[2]))
        BPSlot:SetAlignment(UE.FVector2D(0.5, 0.5))
      end
    end
  end
  self:SetWidgetLuaBindingValue("WidgetSwitcher_ActiveWidgetIndex", ActiveIndex)
  self:SetWidgetLuaBindingValue("List_NotPurchased_Visibility", Len > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP:SetVisibility(self.BlockID and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_IntelEstate:BindEvent_Btn_Click_OnClicked()
  local GSDMod = self:GetOtherSubModule("GameplaySystemDispatcher")
  if GSDMod and GSDMod:CheckIsExclusivityStartedAndQueue("c_UMG_RealtySystem_IntelEstate") then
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

function c_UMG_RealtySystem_IntelEstate:CreateCardIcon(HouseDispatchInfo)
  local DispatchedCharacterList = HouseDispatchInfo.DispatchedCharacterList
  if not DispatchedCharacterList then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_IntelEstate:CreateCardIcon DispatchedCharacterList is nil!")
    return
  end
  local CharacterInstID = DispatchedCharacterList[1]
  if not CharacterInstID then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_IntelEstate:CreateCardIcon CharacterInstID is nil! Index:1")
    return
  end
  local CardIconPath = self:GetCardIconPath(CharacterInstID)
  if CardIconPath then
    self.WidgetBP.Icon_Clerk:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.IconLoader:LoadIcon(CardIconPath, self, self.OnLoadIcon, self.WidgetBP.Icon_Clerk, true)
  end
end

function c_UMG_RealtySystem_IntelEstate:GetCardIconPath(CharacterInstID)
  local CardIconPath
  local CharacterDataSource = _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Server
  if self.PlayerDetailDataModule then
    local CharacterBaseData = self.PlayerDetailDataModule:GetCharacterData(CharacterInstID, CharacterDataSource)
    if not CharacterBaseData then
      _SP.Logger.LogWarn("c_UMG_RealtySystem_IntelEstate:GetCardIconPath CharacterBaseData is nil CharacterInstID:%s", CharacterInstID)
    else
      CardIconPath = self.PlayerDetailDataModule:GetCharacterTeamHeadIcon(CharacterInstID)
    end
  end
  return CardIconPath
end

function c_UMG_RealtySystem_IntelEstate:OnDispatchChanged()
  self:RefreshUI()
end

return c_UMG_RealtySystem_IntelEstate
