local c_UMG_RealtySystem_NearbyEstate = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_NearbyEstate:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_NotPurchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.BlockID = -1
  self.HouseModule = self:GetOtherSubModule("House")
  self.RealtyMainUI = self:GetSubModuleSystem("RealtyMainUI")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.AttrUpListHandle = _SP.MakeClass("Module/CommonSubModule/SubModule_RealtySystem/MainInterface/Controller/lt_RealtyAttrUpList").New(self.ViewModel, self, self.WidgetBP.UniFallView_Attr)
end

function c_UMG_RealtySystem_NearbyEstate:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.AttrUpListHandle then
    self.AttrUpListHandle:OnDestruct()
    self.AttrUpListHandle = nil
  end
end

function c_UMG_RealtySystem_NearbyEstate:OnShow()
  self:RefreshUI()
end

function c_UMG_RealtySystem_NearbyEstate:OnHidden()
end

function c_UMG_RealtySystem_NearbyEstate:SetBasicInfo(InfoDict)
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

function c_UMG_RealtySystem_NearbyEstate:RefreshUI()
  local bVisibility = UE.ESlateVisibility.Collapsed
  local Len = 0
  _SP.Logger.LogFormat("c_UMG_RealtySystem_NearbyEstate >>> RefreshUI >>> BlockID:%s", self.BlockID)
  if self.BlockID > 0 then
    local BlockData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseBlock, self.BlockID)
    if BlockData then
      bVisibility = UE.ESlateVisibility.SelfHitTestInvisible
      local HouseGroup = BlockData.HouseGroup
      if HouseGroup and #HouseGroup > 0 then
        local FirstHouseID = HouseGroup[1]
        local HouseInfo = self.RealtyMainUI:GetHouseInfoByID(FirstHouseID) or {}
        local BusinessName = HouseInfo.BusinessName or ""
        local TotalCount = _SP.SPUtil.CountTableNum(HouseGroup)
        local DisplayName
        if TotalCount > 1 and BlockData.Title and 0 ~= BlockData.Title then
          DisplayName = _SP.MultiLanguageManager:GetLanguageTransData(BlockData.Title)
        else
          DisplayName = BusinessName
        end
        self:SetWidgetLuaBindingValue("Text_Name_Text", DisplayName)
        local bAllOwned = true
        for _, HouseID in ipairs(HouseGroup) do
          local State = self.HouseModule:GetHouseV2State(HouseID)
          if State <= UE.ESPHouseItemState.ToBeOpened then
            bAllOwned = false
            break
          end
        end
        local SurroundState = self.ParentSubModule.SubModuleConfig.BottomSurroundState
        local ActiveIndex = bAllOwned and SurroundState.Purchased or SurroundState.NotPurchased
        self:SetWidgetLuaBindingValue("WidgetSwitcher_ActiveWidgetIndex", ActiveIndex)
        if self.AttrUpListHandle then
          Len = self.AttrUpListHandle:RefreshUI(self.BlockID) or 0
        end
      end
      local BPSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP)
      _SP.Logger.LogFormat("c_UMG_RealtySystem_NearbyEstate >>> RefreshUI >>> \230\168\170\229\157\144\230\160\135:%s, \231\186\181\229\157\144\230\160\135:%s", BlockData.Block2DPos[1], BlockData.Block2DPos[2])
      if BPSlot then
        BPSlot:SetAutoSize(true)
        BPSlot:SetPosition(UE.FVector2D(BlockData.Block2DPos[1], BlockData.Block2DPos[2]))
        BPSlot:SetAlignment(UE.FVector2D(0.5, 0.5))
      end
    end
  end
  self:SetWidgetLuaBindingValue("List_NotPurchased_Visibility", Len > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP:SetVisibility(bVisibility)
end

function c_UMG_RealtySystem_NearbyEstate:BindEvent_Btn_Click_OnClicked()
  local GSDMod = self:GetOtherSubModule("GameplaySystemDispatcher")
  if GSDMod and GSDMod:CheckIsExclusivityStartedAndQueue("c_UMG_RealtySystem_NearbyEstate") then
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

return c_UMG_RealtySystem_NearbyEstate
