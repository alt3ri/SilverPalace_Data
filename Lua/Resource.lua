local Resource = {}
Resource.ResourceConfig = require("Global/GlobalSystem/VersionSystem/ResourceConfig")

function Resource:OnInitialize()
  self:InitializeMediaVar()
  self:InitializeAudioVar()
  self.OnMediaOpenedEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnMediaOpened, self, self.OnPlayerOpened)
end

function Resource:OnUnInitialize()
  if self.OnMediaOpenedEventID then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnMediaOpenedEventID)
    self.OnMediaOpenedEventID = nil
  end
  self:ReleaseAllMediaHandles()
  self:StopLoginBGM()
end

function Resource:InitializeMediaVar()
  self.MediaSystem = UE.USPMediaSystem.Get(_SP.OwningGameInstance)
  self.MediaScene = {
    UpdateLoop = "UpdateLoop",
    LoginLoop = "LoginLoop",
    UpdateToLogin = "UpdateToLogin"
  }
  self.MediaSceneSource = {}
  self.MediaSceneLooping = {
    UpdateLoop = true,
    LoginLoop = true,
    UpdateToLogin = false
  }
  self.CurrentMediaScene = nil
  self.PendingMediaScene = nil
  self.bPlayPendingMediaOnOpen = false
  self.bTextureBoundToMediaPlayer = false
end

function Resource:ResetMediaSceneState()
  self.CurrentMediaScene = nil
  self.PendingMediaScene = nil
  self.bPlayPendingMediaOnOpen = false
end

function Resource:PreloadMedia()
  self:LoadMatTexAndBind()
end

function Resource:LoadMatTexAndBind()
  if not self.MediaSystem or not self.MediaSystem:IsValid() then
    _SP.Logger.LogError("Resource:LoadMatTexAndBind MediaSystem is nil")
    return
  end
  local vidMatPath = self.ResourceConfig.VersionUpdateRes.MatUpdateLoopPath
  local sourceLoopPath = self.ResourceConfig.VersionUpdateRes.SourceUpdateLoopPath
  local bOk, mat, texHandle = UE.USPMediaPlaybackLibrary.CreateMaterialAndTextureForSourcePath(_SP.OwningGameInstance, vidMatPath, sourceLoopPath, "TargetTexture")
  if bOk then
    self.mat = mat
    self.loginTex = texHandle
    self.loginTex:SetAutoClear(false)
  else
    _SP.Logger.LogError("Resource:LoadMatTexAndBind failed mat=" .. tostring(vidMatPath))
  end
  local CPPUIManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGameUIManager.StaticClass())
  if self.mat then
    CPPUIManager:ShowMovieMaterialToBottom(self.mat, 2560, 1080, false)
  end
  self:StartLoadUpdateBgMediaRes()
end

function Resource:StartLoadUpdateBgMediaRes()
  if not self.MediaSystem or not self.MediaSystem:IsValid() then
    return
  end
  local sourceLoopPath = self.ResourceConfig.VersionUpdateRes.SourceUpdateLoopPath
  local playerLoginSourcePath = self.ResourceConfig.LoginRes.SourceLoginPath
  local sourceUpdate2LoginPath = self.ResourceConfig.VersionUpdateRes.SourceUpdate2LoginPath
  self.MSrc_Loop = self.MediaSystem:AcquireSource(sourceLoopPath)
  self.MSrc_Login = self.MediaSystem:AcquireSource(playerLoginSourcePath)
  self.MSource_Update_To_Login = self.MediaSystem:AcquireSource(sourceUpdate2LoginPath)
  self.MediaSceneSource = {
    [self.MediaScene.UpdateLoop] = self.MSrc_Loop,
    [self.MediaScene.LoginLoop] = self.MSrc_Login,
    [self.MediaScene.UpdateToLogin] = self.MSource_Update_To_Login
  }
  for scene, source in pairs(self.MediaSceneSource) do
    if not source or not source:IsHandleValid() then
      _SP.Logger.LogError("Resource:StartLoadUpdateBgMediaRes acquire source failed scene=" .. tostring(scene))
      self:ReleaseAllMediaHandles()
      return
    end
  end
  self.MediaPlayer = self.MediaSystem:CreatePlayerForSource(self.MSrc_Loop)
  if not self.MediaPlayer or not self.MediaPlayer:IsHandleValid() then
    _SP.Logger.LogError("Resource:StartLoadUpdateBgMediaRes create media player failed")
    self:ReleaseAllMediaHandles()
    return
  end
  if self.loginTex and self.loginTex:IsHandleValid() then
    self.bTextureBoundToMediaPlayer = self.loginTex:BindToPlayer(self.MediaPlayer)
  end
  self.PendingMediaScene = self.MediaScene.UpdateLoop
  self.bPlayPendingMediaOnOpen = false
  if not self.MediaPlayer:OpenSource(self.MSrc_Loop, false) then
    _SP.Logger.LogError("Resource:StartLoadUpdateBgMediaRes open update loop source failed")
    self:ReleaseAllMediaHandles()
  end
end

function Resource:CloseMediaPlayer()
  if self.MediaPlayer and self.MediaPlayer:IsHandleValid() then
    self.MediaPlayer:Close()
  end
  self:ResetMediaSceneState()
end

function Resource:CloseLoginBgMedia()
  self:CloseMediaPlayer()
end

function Resource:CloseUpdateLoopBgMedia()
  self:CloseMediaPlayer()
end

function Resource:PauseUpdateLoopBgMedia()
  if self.MediaPlayer and self.MediaPlayer:IsHandleValid() and self.CurrentMediaScene ~= self.MediaScene.LoginLoop then
    self.MediaPlayer:Pause()
  end
end

function Resource:ReleaseLoginMediaTexture()
  _SP.Logger.Log("Resource:ReleaseLoginMediaTexture")
  if self.loginTex and self.loginTex:IsHandleValid() then
    self.loginTex:ReleaseHandle()
    self.loginTex = nil
    self.bTextureBoundToMediaPlayer = false
  end
end

function Resource:ReleaseAllMediaHandles()
  _SP.Logger.Log(string.format("[LoginMediaCleanup] Resource:ReleaseAllMediaHandles begin CurrentMediaScene=%s PendingMediaScene=%s MediaSystemValid=%s", tostring(self.CurrentMediaScene), tostring(self.PendingMediaScene), tostring(self.MediaSystem ~= nil and self.MediaSystem:IsValid())))
  for _, key in ipairs({
    "MediaPlayer",
    "MSrc_Login",
    "MSource_Update_To_Login",
    "MSrc_Loop",
    "loginTex"
  }) do
    local handle = self[key]
    local isValid = nil ~= handle and handle:IsHandleValid()
    _SP.Logger.Log(string.format("[LoginMediaCleanup] Resource:ReleaseAllMediaHandles key=%s Handle=%s ValidBefore=%s", tostring(key), tostring(handle), tostring(isValid)))
    if isValid then
      handle:ReleaseHandle()
      _SP.Logger.Log(string.format("[LoginMediaCleanup] Resource:ReleaseAllMediaHandles key=%s ValidAfter=%s", tostring(key), tostring(handle:IsHandleValid())))
    end
    self[key] = nil
  end
  self:ResetMediaSceneState()
  self.MediaSceneSource = {}
  self.bTextureBoundToMediaPlayer = false
  if nil ~= _SP.UIManager then
    _SP.UIManager:StopBottomMovieTexture()
  end
  self.mat = nil
end

function Resource:OnPlayerOpened(handleId)
  if not self.MediaSystem or not self.MediaSystem:IsValid() then
    return
  end
  local playerHandle = self.MediaSystem:GetPlayerHandleById(handleId)
  if not (playerHandle and playerHandle:IsHandleValid()) or playerHandle ~= self.MediaPlayer then
    return
  end
  if self.PendingMediaScene then
    local openedScene = self.PendingMediaScene
    local bPlayOnOpen = self.bPlayPendingMediaOnOpen
    self.CurrentMediaScene = openedScene
    self.PendingMediaScene = nil
    self.bPlayPendingMediaOnOpen = false
    if bPlayOnOpen then
      self.MediaPlayer:SetLooping(self.MediaSceneLooping[openedScene] == true)
      local bPlayed = self.MediaPlayer:Play()
      _SP.Logger.Log(string.format("Resource:OnPlayerOpened play pending scene=%s result=%s IsPlaying=%s", tostring(openedScene), tostring(bPlayed), tostring(self.MediaPlayer:IsPlaying())))
    end
  end
end

function Resource:IsUpdate2LoginVidPlaying()
  if self.CurrentMediaScene == self.MediaScene.UpdateToLogin and self.MediaPlayer and self.MediaPlayer:IsHandleValid() then
    return self.MediaPlayer:IsPlaying()
  end
  return false
end

function Resource:PlayMediaScene(scene)
  if not self.MediaPlayer or not self.MediaPlayer:IsHandleValid() then
    return false
  end
  local source = self.MediaSceneSource and self.MediaSceneSource[scene]
  if not source or not source:IsHandleValid() then
    _SP.Logger.LogWarn("Resource:PlayMediaScene invalid scene=" .. tostring(scene))
    return false
  end
  if not self.loginTex or not self.loginTex:IsHandleValid() then
    _SP.Logger.LogWarn("Resource:PlayMediaScene loginTex is nil scene=" .. tostring(scene))
    return false
  end
  if not self.bTextureBoundToMediaPlayer then
    self.bTextureBoundToMediaPlayer = self.loginTex:BindToPlayer(self.MediaPlayer)
  end
  local bLoop = self.MediaSceneLooping[scene] == true
  if self.PendingMediaScene == scene then
    self.bPlayPendingMediaOnOpen = true
    _SP.Logger.Log("Resource:PlayMediaScene wait pending open scene=" .. tostring(scene))
    return true
  end
  if self.CurrentMediaScene == scene and not self.PendingMediaScene then
    self.MediaPlayer:SetLooping(bLoop)
    local bPlayed = self.MediaPlayer:Play()
    _SP.Logger.Log(string.format("Resource:PlayMediaScene play opened scene=%s result=%s IsPlaying=%s", tostring(scene), tostring(bPlayed), tostring(self.MediaPlayer:IsPlaying())))
    return bPlayed
  end
  self.MediaPlayer:SetLooping(bLoop)
  self.PendingMediaScene = scene
  self.bPlayPendingMediaOnOpen = false
  if self.MediaPlayer:OpenSource(source, true) then
    return true
  end
  self.PendingMediaScene = nil
  self.CurrentMediaScene = nil
  self.bPlayPendingMediaOnOpen = false
  return false
end

function Resource:StartPlayUpdateLoopVid()
  _SP.Logger.Log("Resource:StartPlayUpdateLoopVid")
  self:PlayMediaScene(self.MediaScene.UpdateLoop)
end

function Resource:StartPlayUpdate2LoginVid()
  _SP.Logger.Log("Resource:StartPlayUpdate2LoginVid")
  self:PlayMediaScene(self.MediaScene.UpdateToLogin)
end

function Resource:StartPlayLoginLoopVid()
  _SP.Logger.Log("Resource:StartPlayLoginLoopVid")
  self:PlayMediaScene(self.MediaScene.LoginLoop)
end

function Resource:InitializeAudioVar()
  self.LoginAudioId = nil
end

function Resource:StartLoginBGM()
  if self.LoginAudioId == nil then
    self.LoginAudioId = _SP.AudioUtil.PlayAudioAt2DSync(13001)
  end
end

function Resource:StopLoginBGM()
  if self.LoginAudioId ~= nil then
    _SP.AudioUtil.StopPlayAudio(self.LoginAudioId)
    self.LoginAudioId = nil
  end
end

return Resource
