local c_UMG_RealtySystem_InteriorEstate = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_InteriorEstate:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Name_NP_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Purchased_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Name_Purchased_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Activate_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SkillNum_Purchase_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Activate_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SkillNum_Purchase_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BlockID = -1
  self.BlockData = nil
  self.HouseModule = self:GetOtherSubModule("House")
  self.RealtyMainUI = self:GetSubModuleSystem("RealtyMainUI")
  self.HomesteadButlerModule = self:GetOtherSubModule("HomesteadButler")
end

function c_UMG_RealtySystem_InteriorEstate:OnUnInitialize()
  if self.OnHouseResidentDeleID then
    if self.HomesteadButlerModule then
      self.HomesteadButlerModule:UnRegisterOnHouseResidentDelegate(self.OnHouseResidentDeleID)
    end
    self.OnHouseResidentDeleID = nil
  end
end

function c_UMG_RealtySystem_InteriorEstate:OnShow()
  self:RefreshUI()
  if self.HomesteadButlerModule then
    self.OnHouseResidentDeleID = self.HomesteadButlerModule:RegisterOnHouseResidentDelegate(self, self.OnHouseResidentChanged)
  end
end

function c_UMG_RealtySystem_InteriorEstate:OnHidden()
  if self.OnHouseResidentDeleID then
    if self.HomesteadButlerModule then
      self.HomesteadButlerModule:UnRegisterOnHouseResidentDelegate(self.OnHouseResidentDeleID)
    end
    self.OnHouseResidentDeleID = nil
  end
end

function c_UMG_RealtySystem_InteriorEstate:SetBasicInfo(InfoDict)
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
  self:_RequestInteriorHouseData(self.BlockID)
end

function c_UMG_RealtySystem_InteriorEstate:RefreshUI()
  local InteriorState = self.ParentSubModule.SubModuleConfig.BottomInteriorState
  local ActiveIndex = InteriorState.NotPurchased
  local Visibility = UE.ESlateVisibility.Collapsed
  _SP.Logger.LogFormat("c_UMG_RealtySystem_InteriorEstate:RefreshUI >>> BlockID:%s", self.BlockID)
  if self.BlockID > 0 then
    local BlockData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseBlock, self.BlockID)
    if BlockData then
      Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      local HouseID = BlockData.HouseGroup[1]
      local HouseInfo = self.RealtyMainUI:GetHouseInfoByID(HouseID)
      local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID)
      if HouseV2Data and HouseInfo then
        if self.HouseModule:IsOwnedHouse(HouseID) then
          local ButlerUID
          if self.HomesteadButlerModule then
            ButlerUID = self.HomesteadButlerModule:GetHouseButlerCharacterUIDByHouseID(HouseID)
          end
          if ButlerUID and 0 ~= ButlerUID then
            ActiveIndex = InteriorState.PurchasedButler
          else
            ActiveIndex = InteriorState.PurchasedNoButler
          end
        end
        self:SetWidgetLuaBindingValue("Text_Name_NP_Text", HouseInfo.BusinessName)
        self:SetWidgetLuaBindingValue("Text_Name_Purchased_Text", HouseInfo.BusinessName)
        self:SetWidgetLuaBindingValue("Text_Name_Purchased_1_Text", HouseInfo.BusinessName)
        if self.HomesteadButlerModule then
          local ActivatedCount, TotalCount = self.HomesteadButlerModule:GetActivatedSkillCount(HouseID)
          self:SetWidgetLuaBindingValue("Text_SkillNum_Purchase_Text", string.format("<Highlight>%s</>/%s", ActivatedCount, TotalCount))
          self:SetWidgetLuaBindingValue("Text_SkillNum_Purchase_1_Text", string.format("<Highlight>%s</>/%s", ActivatedCount, TotalCount))
        end
      end
      _SP.Logger.LogFormat("c_UMG_RealtySystem_InteriorEstate:RefreshUI >>> \229\134\133\230\153\175\230\136\191\228\186\167%s \230\168\170\229\157\144\230\160\135:%s, \231\186\181\229\157\144\230\160\135:%s", HouseID, BlockData.Block2DPos[1], BlockData.Block2DPos[2])
      local BPSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP)
      if BPSlot then
        BPSlot:SetAutoSize(true)
        BPSlot:SetPosition(UE.FVector2D(BlockData.Block2DPos[1], BlockData.Block2DPos[2]))
        BPSlot:SetAlignment(UE.FVector2D(0.5, 0.5))
      end
    end
  end
  self:SetWidgetLuaBindingValue("WidgetSwitcher_ActiveWidgetIndex", ActiveIndex)
  self:SetWidgetLuaBindingLocalizedText("Text_Activate_Text", self.ParentSubModule.SubModuleConfig.InteriorLocID.LearnedCount3)
  self:SetWidgetLuaBindingLocalizedText("Text_Activate_1_Text", self.ParentSubModule.SubModuleConfig.InteriorLocID.LearnedCount3)
  self.WidgetBP:SetVisibility(Visibility)
end

function c_UMG_RealtySystem_InteriorEstate:OnHouseResidentChanged(HouseId, CharacterIdList, ButlerCharacterId)
  self:RefreshUI()
end

function c_UMG_RealtySystem_InteriorEstate:BindEvent_Btn_Click_OnClicked()
  local GSDMod = self:GetOtherSubModule("GameplaySystemDispatcher")
  if GSDMod and GSDMod:CheckIsExclusivityStartedAndQueue("c_UMG_RealtySystem_InteriorEstate") then
    return
  end
  local BlockData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseBlock, self.BlockID)
  if BlockData then
    self.HouseModule:SetNotNeedTransition(true)
    _SP.SystemFunctionController:SwitchDependentGroup("RealtySystemDetailUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "RealtySystemDetailUI", {
      ZoneID = BlockData.ZoneID,
      BlockID = self.BlockID
    })
  end
end

function c_UMG_RealtySystem_InteriorEstate:_RequestInteriorHouseData(BlockID)
  local BlockData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseBlock, BlockID)
  local HouseGroup = BlockData and BlockData.HouseGroup or {}
  if self.HomesteadButlerModule and HouseGroup[1] then
    self.HomesteadButlerModule:RequestHouseButlerInfo(HouseGroup[1])
  end
end

return c_UMG_RealtySystem_InteriorEstate
