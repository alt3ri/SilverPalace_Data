local c_UMG_NavigationTrack_House = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/Controller/c_UMG_NavigationTrack_Base")
local SP_UILib = UE.USPUIFunctionLibrary

function c_UMG_NavigationTrack_House:OnInitialize()
  local NavSubModule = _SP.ModuleManager.CurrentModule.SubModules.NavigationSubModule
  if NavSubModule then
    self.NavSys = NavSubModule:GetSubModuleSystem("Navigation")
  end
  self.houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  self.houseHandler = self.houseModule:RegisterHouseV2ChangeStateDelegate(self, self.HouseStateChange)
  self.IconTable = {}
  self.DelegateTable = {}
  self:RefreshDisplay()
end

function c_UMG_NavigationTrack_House:OnUnInitialize()
  if self.DelegateTable ~= nil and not _SP.SPUtil.TableIsEmpty(self.DelegateTable) then
    for _, v in pairs(self.DelegateTable) do
      _SP.LoadManager:ReleaseLoadHandle(v)
    end
  end
  self.DelegateTable = {}
  self.IconTable = {}
  if self.houseModule then
    self.houseModule:UnRegisterHouseV2ChangeStateDelegate(self.houseHandler)
    self.houseHandler = nil
  end
  self.houseModule = nil
end

function c_UMG_NavigationTrack_House:OnShow()
  if self.WidgetBP and self.WidgetBP.Navigation_In then
    self:PlayAnimation("Navigation_In")
  end
  self:RefreshDisplay()
end

function c_UMG_NavigationTrack_House:OnHidden()
end

function c_UMG_NavigationTrack_House:HouseStateChange(houseID, HouseState)
  self:RefreshDisplay()
end

function c_UMG_NavigationTrack_House:RefreshDisplay()
  if not self.NavSys then
    local NavSubModule = _SP.ModuleManager.CurrentModule.SubModules.NavigationSubModule
    if NavSubModule then
      self.NavSys = NavSubModule:GetSubModuleSystem("Navigation")
    end
    return
  end
  if self.WidgetBP then
    self.PointInfo = self.NavSys:GetNavPointInfo(self.NavType, self.PointID)
    if self.PointInfo then
      local houseObj = self.houseModule:GetHouseV2Data(self.PointInfo.NavNPCID)
      if houseObj then
        self.PointInfo.IconPath = self.houseModule:GetHouseIconPath(houseObj.HouseID)
      end
      if not self.PointInfo.bShowArrow then
        SP_UILib.SetRenderTransformAngle(self.WidgetBP.NavPoint, self.PointInfo.UIAngle)
        self.WidgetBP.CanvasPanel_Arrow:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
      if self.PointInfo.IconPath then
        if self.IconTable[self.PointInfo.IconPath] and type(self.IconTable[self.PointInfo.IconPath]) == "userdata" then
          SP_UILib.SetImageBrushFromTexture(self.WidgetBP.NavPoint, self.IconTable[self.PointInfo.IconPath], false)
        else
          self.IconTable[self.PointInfo.IconPath] = -1
          self.DelegateTable[#self.DelegateTable + 1] = _SP.LoadManager:AsyncLoadAsset(self.PointInfo.IconPath, self, self.OnTaskTypeNavIconLoaded, {
            self.PointInfo.IconPath,
            self.WidgetBP
          }, "Navigation")
        end
      end
    end
  end
end

function c_UMG_NavigationTrack_House:OnTaskTypeNavIconLoaded(DelegateID, Image, IconPath, Widget, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_NavigationTrack_House:OnTaskTypeNavIconLoaded load failed, IconPath=%s, ErrorCode=%s", tostring(IconPath), tostring(ErrorCode))
    return
  end
  if nil == Image then
    _SP.Logger.LogError("c_UMG_NavigationTrack_House:OnTaskTypeNavIconLoaded Image is nil, IconPath=%s", tostring(IconPath))
    return
  end
  self.IconTable[IconPath] = Image
  if self.WidgetBP.NavPoint then
    SP_UILib.SetImageBrushFromTexture(self.WidgetBP.NavPoint, self.IconTable[IconPath], false)
  end
end

return c_UMG_NavigationTrack_House
