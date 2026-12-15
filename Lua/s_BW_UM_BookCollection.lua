local s_BW_UM_BookCollection = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_UM_BookCollection:OnConstruct()
  self.BookCollectionData = {}
  self.Handle_SC_URBAN_MEMORY_READ_BOOK_RESPONSE = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_URBAN_MEMORY_READ_BOOK_RESPONSE.cmd, self, self.On_SC_URBAN_MEMORY_READ_BOOK_RESPONSE_Rsp)
end

function s_BW_UM_BookCollection:OnInitialize()
  self.GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
  if self.GameplaySystemDispatcher then
    self.GameplaySystemHandle = self.GameplaySystemDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.BookCollectionContentUI)
    self.GameplaySystemHandle:RegistSystemActivePrepare(self, self.OnGameSystemActivePrepare)
    self.GameplaySystemHandle:RegistSystemActiveStart(self, self.OnGameSystemActiveStart)
    self.GameplaySystemHandle:RegistSystemDeActivePrepare(self, self.OnGameSystemDeActivePrepare)
    self.GameplaySystemHandle:RegistSystemDeActiveStart(self, self.OnGameSystemDeActiveStart)
  end
end

function s_BW_UM_BookCollection:OnUnInitialize()
  if self.Handle_SC_URBAN_MEMORY_READ_BOOK_RESPONSE then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_SC_URBAN_MEMORY_READ_BOOK_RESPONSE)
    self.Handle_SC_URBAN_MEMORY_READ_BOOK_RESPONSE = nil
  end
  if nil ~= self.GameplaySystemDispatcher then
    self.GameplaySystemDispatcher:ReleaseSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.BookCollectionContentUI)
    self.GameplaySystemHandle = nil
    self.GameplaySystemDispatcher = nil
  end
end

function s_BW_UM_BookCollection:OnInitializeNetworkData()
end

function s_BW_UM_BookCollection:OnGameSystemActivePrepare(Params, OutActivePrepareParams)
  if self.UrbanMemoryBookUIModules == nil then
    self.UrbanMemoryBookUIModules = {
      "UrbanMemoryBookUI"
    }
  end
  OutActivePrepareParams.PlayFadeIn = false
  OutActivePrepareParams.EnterWorldState = UE.EWorldState.EWS_UISystem
  OutActivePrepareParams.RequestGamePause = _SP.CommonDefine.PauseGameReason.UISystem
  OutActivePrepareParams.LoadSubModules = self.UrbanMemoryBookUIModules
end

function s_BW_UM_BookCollection:OnGameSystemActiveStart(Params)
  if self.GameplaySystemHandle ~= nil then
    _SP.Logger.Log("s_BW_UM_BookCollection:OnGameSystemActiveStart")
    self.GameplaySystemHandle:OnSystemActiveFinished({BlinkBlackOut = false})
    local BookParams = Params[1]
    if nil == BookParams then
      _SP.Logger.LogError("s_BW_UM_BookCollection:OnGameSystemActiveStart params Error.")
      self.GameplaySystemHandle:TryExit()
      return
    end
    local BookUIID = BookParams.BookUIID
    if nil ~= BookUIID then
      _SP.Logger.LogFormat("s_BW_UM_BookCollection:OnGameSystemActiveStart BookUIID: %d", BookUIID)
      local UrbanMemoryBookUIModule = _SP.ModuleManager.CurrentModule.SubModules.UrbanMemoryBookUI
      if UrbanMemoryBookUIModule then
        local UrbanMemoryViewSystem = UrbanMemoryBookUIModule:GetSubModuleSystem("UrbanMemoryViewSystem")
        if UrbanMemoryViewSystem then
          local IsSucceeded = UrbanMemoryViewSystem:OpenBookUIByBookUIID(BookUIID)
          if not IsSucceeded then
            self.GameplaySystemHandle:TryExit()
          end
        else
          self.GameplaySystemHandle:TryExit()
        end
      else
        self.GameplaySystemHandle:TryExit()
      end
      _SP.Logger.LogFormat("s_BW_UM_BookCollection:OnGameSystemActiveStart Done")
    else
      self.GameplaySystemHandle:TryExit()
    end
  end
end

function s_BW_UM_BookCollection:OnGameSystemDeActivePrepare(Params, OutDeActivePrepareParams)
  if self.UrbanMemoryBookUIModules == nil then
    self.UrbanMemoryBookUIModules = {
      "UrbanMemoryBookUI"
    }
  end
  OutDeActivePrepareParams.LeaveWorldState = UE.EWorldState.EWS_UISystem
  OutDeActivePrepareParams.CancelGamePause = _SP.CommonDefine.PauseGameReason.UISystem
  OutDeActivePrepareParams.UnLoadSubModules = self.UrbanMemoryBookUIModules
  OutDeActivePrepareParams.PlayFadeIn = false
end

function s_BW_UM_BookCollection:OnGameSystemDeActiveStart(Params)
  if self.GameplaySystemHandle ~= nil then
    self.GameplaySystemHandle:OnSystemDeActiveFinished()
  end
end

function s_BW_UM_BookCollection:TryExitGameSystem()
  if self.GameplaySystemHandle ~= nil then
    self.GameplaySystemHandle:TryExit()
  end
end

function s_BW_UM_BookCollection:Send_CS_URBAN_MEMORY_READ_BOOK_REQUEST_Req(BookCollectionID)
end

function s_BW_UM_BookCollection:On_SC_URBAN_MEMORY_READ_BOOK_RESPONSE_Rsp(msg)
  if msg and 0 == msg.result then
    self.BookCollectionData[msg.book_item_id] = true
    self.ParentSubModule.Delegate_RefreshBookCollectionUI:Broadcast(msg.book_item_id)
  else
    _SP.Logger.LogFormat("s_BW_UM_BookCollection:On_SC_URBAN_MEMORY_READ_BOOK_RESPONSE_Rsp --- result: %d", msg.result)
  end
end

return s_BW_UM_BookCollection
