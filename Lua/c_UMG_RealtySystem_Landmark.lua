local c_UMG_RealtySystem_Landmark = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_Landmark:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Name_NP_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Deploying_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_CD_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Finished_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_ND_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Deployed_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_NotPurchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.BlockID = -1
  self.BlockData = nil
  self.HouseModule = self:GetOtherSubModule("House")
  self.RealtyMainUI = self:GetSubModuleSystem("RealtyMainUI")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.AttrUpListHandle = _SP.MakeClass("Module/CommonSubModule/SubModule_RealtySystem/MainInterface/Controller/lt_RealtyAttrUpList").New(self.ViewModel, self, self.WidgetBP.UniFallView_Attr)
  self.ActiveIndex = 0
end

function c_UMG_RealtySystem_Landmark:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.AttrUpListHandle then
    self.AttrUpListHandle:OnDestruct()
    self.AttrUpListHandle = nil
  end
  self:ClearCoreTickHandle()
end

function c_UMG_RealtySystem_Landmark:OnShow()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self:RefreshUI()
end

function c_UMG_RealtySystem_Landmark:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_RealtySystem_Landmark:OnLoadIcon(Image)
  if Image then
    self.WidgetBP.Icon_Reward_ND:SetBrushFromTexture(Image)
    self.WidgetBP.Icon_Reward_Deploying:SetBrushFromTexture(Image)
    self.WidgetBP.Icon_Reward_Deployed:SetBrushFromTexture(Image)
  end
end

function c_UMG_RealtySystem_Landmark:SetBasicInfo(InfoDict)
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

function c_UMG_RealtySystem_Landmark:CreateCoreTickHandle()
  if not self.OnCoreTickHandle then
    self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
end

function c_UMG_RealtySystem_Landmark:ClearCoreTickHandle()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_RealtySystem_Landmark:RefreshUI()
  local ActiveIndex = 0
  local Len = 0
  _SP.Logger.LogFormat("c_UMG_RealtySystem_Landmark >>> RefreshUI >>> BlockID:%s", self.BlockID)
  self.WidgetBP:SetVisibility(self.BlockData and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if not self.BlockData then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Landmark >>> RefreshUI >>> BlockData is nil, BlockID is %s", self.BlockID)
    self:SetWidgetLuaBindingValue("List_NotPurchased_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local HouseID = self.BlockData.HouseGroup[1]
  local HouseInfo = self.RealtyMainUI:GetHouseInfoByID(HouseID)
  local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID)
  local RealtySystemModule = self:GetOtherSubModule("RealtySystem")
  if HouseV2Data and HouseInfo then
    local DispatchInfo = self.HouseModule:GetDispatchInfoConst(HouseID) or {}
    ActiveIndex = self.RealtyMainUI:GetDynamicHouseIconActiveIndex(_SP.DataManager.DataEnumTypeConfig.HouseType.Landmark, DispatchInfo.DispatchState, HouseV2Data.State)
    if self.AttrUpListHandle then
      Len = self.AttrUpListHandle:RefreshUI(self.BlockID) or 0
    end
    local RewardItemList = {}
    if RealtySystemModule then
      RewardItemList = RealtySystemModule:GetRewardItemListByHouseID(HouseID)
    end
    if _SP.SPUtil.CountTableNum(RewardItemList) > 0 then
      local RewardInfo = RewardItemList[1] or {}
      local ItemID = RewardInfo.ItemID or 0
      local ItemUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ItemID) or {}
      local ItemIconPath = ItemUIInfo.HudIcon
      if self.IconLoader and ItemIconPath then
        self.IconLoader:LoadIcon(ItemIconPath, self, self.OnLoadIcon)
      end
    end
    self.WidgetBP.Img_Bg_Icon:SetVisibility(Len > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Text_Name_ND_Text", HouseInfo.BusinessName)
    self:SetWidgetLuaBindingValue("Text_Name_NP_Text", HouseInfo.BusinessName)
    self:SetWidgetLuaBindingLocalizedText("Text_Finished_Text", 1920100161)
    self:SetWidgetLuaBindingValue("Text_Name_Deploying_Text", HouseInfo.BusinessName)
    self:SetWidgetLuaBindingValue("Text_Name_Deployed_Text", HouseInfo.BusinessName)
  end
  self:SetWidgetLuaBindingValue("List_NotPurchased_Visibility", Len > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  _SP.Logger.LogFormat("c_UMG_RealtySystem_Landmark >>> RefreshUI >>> \229\156\176\230\160\135\229\187\186\231\173\145%s \230\168\170\229\157\144\230\160\135:%s, \231\186\181\229\157\144\230\160\135:%s", HouseID, self.BlockData.Block2DPos[1], self.BlockData.Block2DPos[2])
  local BPSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP)
  if BPSlot then
    BPSlot:SetAutoSize(true)
    BPSlot:SetPosition(UE.FVector2D(self.BlockData.Block2DPos[1], self.BlockData.Block2DPos[2]))
    BPSlot:SetAlignment(UE.FVector2D(0.5, 0.5))
  end
  self.ActiveIndex = ActiveIndex
  self:RefreshDispatchCountdown()
  self:ClearCoreTickHandle()
  self:CreateCoreTickHandle()
  self:SetWidgetLuaBindingValue("WidgetSwitcher_ActiveWidgetIndex", self.ActiveIndex)
end

function c_UMG_RealtySystem_Landmark:RefreshDispatchCountdown()
  if not self.BlockData then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Landmark RefreshDispatchCountdown BlockData is nil BlockID is %s", self.BlockID)
    return
  end
  local HouseID = self.BlockData.HouseGroup[1] or 0
  local DispatchInfo = self.HouseModule:GetDispatchInfoConst(HouseID) or {}
  local TimeStr, DiffSeconds = string.format("%02d:%02d:%02d", 0, 0, 0)
  if _SP.GameTimeClockSystem:IsServerTimeValid() then
    local CurrTimeStamp = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
    if DispatchInfo.EndDispatchTime and 0 ~= DispatchInfo.EndDispatchTime then
      DiffSeconds = math.max(DispatchInfo.EndDispatchTime - CurrTimeStamp, 0)
      local Days = math.floor(DiffSeconds / 86400)
      local RemainingSeconds = DiffSeconds % 86400
      local Hours = math.floor(RemainingSeconds / 3600)
      RemainingSeconds = RemainingSeconds % 3600
      local Minutes = math.floor(RemainingSeconds / 60)
      local Seconds = RemainingSeconds % 60
      TimeStr = string.format("%02d:%02d:%02d", Hours, Minutes, Seconds)
    end
  end
  self:SetWidgetLuaBindingValue("Text_CD_Text", TimeStr)
end

function c_UMG_RealtySystem_Landmark:OnCoreTick(DeltaTime)
  self:RefreshDispatchCountdown()
  if self.WidgetBP:IsHovered() then
    _SP.Logger.LogFormat("c_UMG_RealtySystem_Landmark \232\147\157\229\155\190\229\164\132\228\186\142hover\230\128\129\228\184\173")
  end
end

function c_UMG_RealtySystem_Landmark:BindEvent_Btn_Click_OnClicked()
  local GSDMod = self:GetOtherSubModule("GameplaySystemDispatcher")
  if GSDMod and GSDMod:CheckIsExclusivityStartedAndQueue("c_UMG_RealtySystem_Landmark") then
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

function c_UMG_RealtySystem_Landmark:BindEvent_Btn_Click_OnHovered()
  if self.BlockData then
    local HouseID = self.BlockData.HouseGroup[1]
    local HouseInfo = self.RealtyMainUI:GetHouseInfoByID(HouseID) or {}
    _SP.Logger.LogFormat("c_UMG_RealtySystem_Landmark BindEvent_Btn_Click_OnHovered \230\136\191\228\186\167ID:%s, \229\156\176\228\186\167\229\155\190\230\160\135:%s, \230\149\180\228\189\147\230\130\172\229\129\156\231\138\182\230\128\129:%s, \230\140\137\233\146\174\230\130\172\229\129\156\231\138\182\230\128\129:%s", HouseID, HouseInfo.FullShopAddressSub, self.WidgetBP:IsHovered(), self.WidgetBP.Btn_Click:IsHovered())
  end
end

function c_UMG_RealtySystem_Landmark:BindEvent_Btn_Click_OnUnhovered()
  if self.BlockData then
    local HouseID = self.BlockData.HouseGroup[1]
    local HouseInfo = self.RealtyMainUI:GetHouseInfoByID(HouseID) or {}
    _SP.Logger.LogFormat("c_UMG_RealtySystem_Landmark BindEvent_Btn_Click_OnUnhovered \230\136\191\228\186\167ID:%s, \229\156\176\228\186\167\229\155\190\230\160\135:%s, \230\149\180\228\189\147\230\130\172\229\129\156\231\138\182\230\128\129:%s, \230\140\137\233\146\174\230\130\172\229\129\156\231\138\182\230\128\129:%s", HouseID, HouseInfo.FullShopAddressSub, self.WidgetBP:IsHovered(), self.WidgetBP.Btn_Click:IsHovered())
  end
end

return c_UMG_RealtySystem_Landmark
