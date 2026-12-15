local lt_RealtyAttrUpList = {}

local function _attrTypeAsc(a, b)
  return a < b
end

function lt_RealtyAttrUpList:OnConstruct(ViewModel, ParentController, WidgetBP)
  self.ViewModel = ViewModel
  self.ParentController = ParentController
  self.AttrUniFallView = WidgetBP
  self.HouseModule = ParentController:GetOtherSubModule("House")
  self.RealtySMC = ParentController.ParentSubModule.SubModuleConfig
  self.BlockID = -1
  self.AttrTypeList = {}
  self:InitUniFallView()
end

function lt_RealtyAttrUpList:OnDestruct()
  self:UnInitUniFallView()
end

function lt_RealtyAttrUpList:InitUniFallView()
  self.InitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.AttrUniFallView.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.ReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.AttrUniFallView.BP_OnEntryReleased, self, self.OnEntryReleased)
end

function lt_RealtyAttrUpList:UnInitUniFallView()
  if self.InitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.InitHandle)
    self.InitHandle = nil
  end
  if self.ReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ReleaseHandle)
    self.ReleaseHandle = nil
  end
end

function lt_RealtyAttrUpList:RefreshUI(BlockID)
  self.BlockID = BlockID
  self.AttrTypeList = {}
  if BlockID and BlockID > 0 then
    local BlockData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseBlock, BlockID)
    if BlockData and BlockData.HouseGroup and BlockData.HouseGroup[1] then
      local HouseID = BlockData.HouseGroup[1]
      local AttrInfoList = self.HouseModule:GetHousePreviewAttribute(HouseID)
      for _, AttrInfo in ipairs(AttrInfoList) do
        table.insert(self.AttrTypeList, AttrInfo[1])
      end
      table.sort(self.AttrTypeList, _attrTypeAsc)
    end
  end
  local Len = #self.AttrTypeList
  if self.AttrUniFallView:GetEntryListNum() ~= Len then
    self.AttrUniFallView:BP_SetListItems(Len)
  else
    self.AttrUniFallView:BP_ResetItems(Len)
  end
  return Len
end

function lt_RealtyAttrUpList:OnLoadIcon(Image, Widget)
  if Image and Widget then
    Widget:SetBrushFromTexture(Image)
  end
end

function lt_RealtyAttrUpList:OnEntryInitialized(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local AttrType = self.AttrTypeList[LuaIndex]
  if not AttrType then
    Widget.Icon_Attr:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local AttrIconPath = self.RealtySMC.HouseAttrUpIconPath[AttrType]
  if AttrIconPath then
    self.ParentController.IconLoader:LoadIcon(AttrIconPath, self, self.OnLoadIcon, Widget.Icon_Attr)
  end
  Widget.Icon_Attr:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function lt_RealtyAttrUpList:OnEntryReleased(DelegateID, Index, Widget)
end

return lt_RealtyAttrUpList
