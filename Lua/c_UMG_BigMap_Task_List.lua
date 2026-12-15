local c_UMG_BigMap_Task_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_Task_List:OnInitialize()
  self.BigMapSys = self.ParentSubModule.SubSystems.BigMap
  self.BigMapSys.SetOverlapTagListEvent:Bind(self, self.SetOverlapTagList)
  self.BindTable = {}
  self.EntryInitializedBindID = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.FallView_List.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.BigMapSys.PlayTagListCloseAnimationEvent:Bind(self, self.PlayTagListCloseAnimation)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_BigMap_Task_List:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryInitializedBindID)
  self.BigMapSys.SetOverlapTagListEvent:UnBind()
  self.BigMapSys.PlayTagListCloseAnimationEvent:UnBind()
  self:ClearBindTable()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_BigMap_Task_List:SetOverlapTagList(OverlapTagList)
  self.OverlapTagList = OverlapTagList
  self:RefreshList()
end

function c_UMG_BigMap_Task_List:RefreshList()
  self.WidgetBP:StopAllAnimations()
  if self.AnimTimer then
    self.AnimTimer:Pause()
    self.AnimTimer:UnBind()
    self.AnimTimer = nil
  end
  self:PlayAnimation("In_Option")
  self.BigMapSys.LowLayerCloseEvent:ExecuteIfBind()
  local len = #self.OverlapTagList
  self.WidgetBP.FallView_List:BP_SetListItems(len)
end

function c_UMG_BigMap_Task_List:OnEntryInitialized(DelegateID, itemIndex, item)
  local index = itemIndex + 1
  local itemData = self.OverlapTagList[index].TagInfoWrap
  if self.BindTable[item] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTable[item])
  end
  item.TextBlock_Action:SetText(self.BigMapSys:GetTagName(itemData.TagInfo.TagType, itemData.TagInfo.TagID))
  local IconState = self.OverlapTagList[index].IconState
  if IconState then
    self.IconLoader:LoadIcon(IconState:GetIconPath(), self, self.OnLoadIcon, item, "Image_Icon", "BigWorld")
  else
    self.IconLoader:LoadIcon(itemData.TagInfo.IconPath, self, self.OnLoadIcon, item, "Image_Icon", "BigWorld")
  end
  local BindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(item.Status_Button.OnClicked, self, self.OnTagClick, itemData.TagInfo)
  self.BindTable[item] = BindID
end

function c_UMG_BigMap_Task_List:OnTagClick(DelegateID, TagInfo)
  self.BigMapSys:OnClickTag(TagInfo)
end

function c_UMG_BigMap_Task_List:OnLoadIcon(IconObject, ImgWidget, ImgWidgetIconName)
  local ShowImage = ImgWidget[ImgWidgetIconName]
  ShowImage:SetBrushFromTexture(IconObject, false)
end

function c_UMG_BigMap_Task_List:ClearBindTable()
  for i, v in ipairs(self.BindTable) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindTable = {}
end

function c_UMG_BigMap_Task_List:PlayTagListCloseAnimation(isFast)
  self.BigMapSys:StopTagAnimation()
  if isFast then
    if self.AnimTimer then
      self.AnimTimer:Execute()
      self.AnimTimer:UnBind()
      self.AnimTimer = nil
      return
    end
    self:OnPlayOutEnd()
    return
  end
  self.WidgetBP:StopAllAnimations()
  self:PlayAnimation("Out_Option")
  self.AnimTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.AnimTimer:Bind(self, self.OnPlayOutEnd)
  self.AnimTimer:Start(false, self.WidgetBP.Out_Option:GetEndTime())
  self:RegisterTickEvent()
end

function c_UMG_BigMap_Task_List:RegisterTickEvent()
  self.BindID_BigMapUpdate = self.BigMapSys.BigMapUpdate:Register(self, self.OnTick)
end

function c_UMG_BigMap_Task_List:UnRegisterTickEvent()
  self.BigMapSys.BigMapUpdate:UnRegister(self.BindID_BigMapUpdate)
end

function c_UMG_BigMap_Task_List:OnPlayOutEnd()
  self:EmptyAnimTimerEvent()
  self.ViewModel:CloseWidget("UMG_BigMap_TaskList")
end

function c_UMG_BigMap_Task_List:EmptyAnimTimerEvent()
  if self.AnimTimer then
    self.AnimTimer:Reset()
    self.AnimTimer = nil
    self:UnRegisterTickEvent()
  end
end

function c_UMG_BigMap_Task_List:OnTick(DeltaTime)
  if self.AnimTimer then
    self.AnimTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_BigMap_Task_List:OnShow()
end

function c_UMG_BigMap_Task_List:OnHidden()
  self.BigMapSys.LowLayerOpenEvent:ExecuteIfBind()
end

function c_UMG_BigMap_Task_List:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    self.BigMapSys:CloseTagList()
    return true
  end
  return true
end

return c_UMG_BigMap_Task_List
