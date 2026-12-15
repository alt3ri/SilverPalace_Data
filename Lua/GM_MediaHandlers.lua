local ResourceConfig = require("Global/GlobalSystem/VersionSystem/ResourceConfig")

local function Trim(Value)
  return tostring(Value or ""):match("^%s*(.-)%s*$")
end

local function IsTrue(Value)
  if nil == Value or "" == Value then
    return true
  end
  local Normalized = string.lower(tostring(Value))
  return "0" ~= Normalized and "false" ~= Normalized and "no" ~= Normalized and "off" ~= Normalized
end

local function FileExists(Path)
  return nil ~= Path and "" ~= Path and UE.UBlueprintPathsLibrary.FileExists(Path)
end

local function ResolveMediaPath(InputPath)
  local Path = Trim(InputPath):gsub("\\", "/")
  if "" == Path then
    return nil
  end
  if Path:sub(1, 6) == "/Game/" or Path:sub(1, 2) == "./" or Path:sub(2, 2) == ":" or Path:find("://", 1, true) then
    return Path
  end
  local FullContentPath = _SP.PathUtil.CombinePathByType(Path, _SP.PathUtil.DirectoryType.Content)
  if FileExists(FullContentPath) then
    return "./" .. Path
  end
  local RelativeMoviePath = Path:gsub("%.usm$", "")
  local MoviePath = _SP.PathUtil.GetMoviePath(RelativeMoviePath)
  if nil ~= MoviePath and "" ~= MoviePath then
    return MoviePath
  end
  return nil
end

local function GetUIManager()
  local SystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if not SystemManager then
    return nil
  end
  return SystemManager:GetGameSystem(UE.USPGameUIManager.StaticClass())
end

local function ShowToast(Message)
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local PopupModule = CurrentModule and CurrentModule:GetSubModule("Popup")
  local PopupSystem = PopupModule and PopupModule:GetSubModuleSystem("PopupSystem")
  if PopupSystem then
    PopupSystem:ShowToastWidget(Message)
  end
end

local function ReleaseHandle(Handle)
  if Handle and Handle:IsHandleValid() then
    Handle:ReleaseHandle()
  end
end

local function ReleaseSequence(Self)
  for _, Slot in ipairs(Self.GMMediaSequenceSlots or {}) do
    if Slot.OpenedBindID then
      _SP.DelegateEntry:UnRegisterCppDelegate(Slot.OpenedBindID)
    end
    if Slot.EndedBindID then
      _SP.DelegateEntry:UnRegisterCppDelegate(Slot.EndedBindID)
    end
    ReleaseHandle(Slot.Player)
    ReleaseHandle(Slot.Source)
    ReleaseHandle(Slot.Texture)
  end
  Self.GMMediaSequenceSlots = nil
  Self.GMMediaSequenceCurrentIndex = nil
  Self.GMMediaSequenceUIManager = nil
  Self.bGMMediaSequenceRunning = false
end

local function ReleasePlayback(Self, bStopDisplay)
  local bHadPlayback = Self.GMMediaPlayer ~= nil or nil ~= Self.GMMediaSource or nil ~= Self.GMMediaTexture or nil ~= Self.GMMediaMaterial or Self.bGMMediaSequenceRunning == true
  if bStopDisplay and bHadPlayback then
    local UIManager = Self.GMMediaUIManager or GetUIManager()
    if UIManager then
      UIManager:StopBottomMovieTexture()
    end
  end
  ReleaseHandle(Self.GMMediaPlayer)
  ReleaseHandle(Self.GMMediaSource)
  ReleaseHandle(Self.GMMediaTexture)
  Self.GMMediaPlayer = nil
  Self.GMMediaSource = nil
  Self.GMMediaTexture = nil
  Self.GMMediaMaterial = nil
  Self.GMMediaUIManager = nil
  Self.GMMediaResolvedPath = nil
  ReleaseSequence(Self)
end

local function GetTenPullCeremonyPaths(HighestRare)
  local Config = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GachaConstConfig)
  if not Config then
    return nil, "\232\175\187\229\143\150 C_GachaConstConfig \229\164\177\232\180\165"
  end
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  if not PlayerInfo then
    return nil, "\231\142\169\229\174\182\228\191\161\230\129\175\228\184\141\229\143\175\231\148\168\239\188\140\230\151\160\230\179\149\229\136\164\230\150\173\231\148\183\229\165\179\228\184\187\232\167\134\233\162\145"
  end
  local Gender = PlayerInfo.gender
  local IsMale = Gender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE
  if not IsMale and Gender ~= _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE then
    return nil, "\231\142\169\229\174\182\230\128\167\229\136\171\233\157\158\230\179\149\239\188\154" .. tostring(Gender)
  end
  local StartPath, MiddlePath
  if IsMale then
    StartPath = 5 == HighestRare and Config.CeremonyStartMale5Star or Config.CeremonyStartMale
    MiddlePath = Config.CeremonyMiddleMaleMulti
  else
    StartPath = 5 == HighestRare and Config.CeremonyStartFemale5Star or Config.CeremonyStartFemale
    MiddlePath = Config.CeremonyMiddleFemaleMulti
  end
  local EndPathByRare = {
    [3] = Config.CeremonyEnd3Star,
    [4] = Config.CeremonyEnd4Star,
    [5] = Config.CeremonyEnd5Star
  }
  local Paths = {
    StartPath,
    MiddlePath,
    EndPathByRare[HighestRare]
  }
  for Index = 1, 3 do
    if nil == Paths[Index] or tostring(Paths[Index]) == "" then
      return nil, string.format("\230\138\189\229\141\161\231\172\172%d\230\174\181\232\167\134\233\162\145\232\183\175\229\190\132\230\156\170\233\133\141\231\189\174", Index)
    end
  end
  return Paths
end

local function OpenSequenceSlot(Slot)
  if Slot.bOpenRequested then
    return true
  end
  Slot.bOpenRequested = true
  if Slot.Player:OpenSource(Slot.Source, false) then
    return true
  end
  Slot.bOpenRequested = false
  return false
end

local function StartSequenceSlot(Self, Slot)
  if Slot.bStarted then
    return true
  end
  if not Slot.bOpened then
    Slot.bPlayWhenOpened = true
    return true
  end
  Self.GMMediaSequenceUIManager:ShowMovieMaterialToBottom(Slot.Material, 2560, 1080, false)
  Slot.Player:SetLooping(false)
  if not Slot.Player:Play() then
    return false
  end
  Slot.bStarted = true
  Slot.bPlayWhenOpened = false
  if 2 == Slot.Index then
    local ThirdSlot = Self.GMMediaSequenceSlots and Self.GMMediaSequenceSlots[3]
    if ThirdSlot and not OpenSequenceSlot(ThirdSlot) then
      return false
    end
  end
  return true
end

local function CreateSequenceSlot(Self, MediaSystem, UIManager, Path, Index)
  local ResolvedPath = ResolveMediaPath(Path)
  if not ResolvedPath then
    return nil, string.format("\231\172\172%d\230\174\181\232\167\134\233\162\145\232\183\175\229\190\132\232\167\163\230\158\144\229\164\177\232\180\165\239\188\154%s", Index, tostring(Path))
  end
  local Source = MediaSystem:AcquireSource(ResolvedPath)
  if not Source or not Source:IsHandleValid() then
    return nil, string.format("\231\172\172%d\230\174\181 AcquireSource \229\164\177\232\180\165\239\188\154%s", Index, tostring(ResolvedPath))
  end
  local Player = MediaSystem:CreatePlayerForSource(Source)
  if not Player or not Player:IsHandleValid() then
    ReleaseHandle(Source)
    return nil, string.format("\231\172\172%d\230\174\181 CreatePlayerForSource \229\164\177\232\180\165", Index)
  end
  local MaterialPath = ResourceConfig.VersionUpdateRes.MatUpdateLoopPath
  local bCreated, Material, Texture = UE.USPMediaPlaybackLibrary.CreateMaterialAndTextureForSourcePath(_SP.OwningGameInstance, MaterialPath, ResolvedPath, "TargetTexture")
  if not (bCreated and Material and Texture) or not Texture:IsHandleValid() then
    ReleaseHandle(Player)
    ReleaseHandle(Source)
    ReleaseHandle(Texture)
    return nil, string.format("\231\172\172%d\230\174\181\229\136\155\229\187\186\232\167\134\233\162\145\230\157\144\232\180\168\230\136\150\231\186\185\231\144\134\229\164\177\232\180\165", Index)
  end
  Texture:SetAutoClear(false)
  if not Texture:BindToPlayer(Player) then
    ReleaseHandle(Player)
    ReleaseHandle(Source)
    ReleaseHandle(Texture)
    return nil, string.format("\231\172\172%d\230\174\181 BindToPlayer \229\164\177\232\180\165", Index)
  end
  local Slot = {
    Index = Index,
    Path = ResolvedPath,
    Source = Source,
    Player = Player,
    Texture = Texture,
    Material = Material,
    bOpened = false,
    bOpenRequested = false,
    bPlayWhenOpened = false,
    bStarted = false
  }
  Slot.OpenedBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Player.OnOpened, Self, Self.GMMedia_OnSequencePlayerOpened, Index)
  Slot.EndedBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Player.OnEnded, Self, Self.GMMedia_OnSequencePlayerEnded, Index)
  return Slot
end

return function(GMSystem)
  local PreviousOnUnInitialize = GMSystem.OnUnInitialize
  
  function GMSystem:OnUnInitialize(...)
    ReleasePlayback(self, true)
    return PreviousOnUnInitialize(self, ...)
  end
  
  function GMSystem:GMMedia_PlayPath(Param1, Param2)
    local InputPath = type(Param1) == "table" and Param1[1] or nil
    local ResolvedPath = ResolveMediaPath(InputPath)
    if not ResolvedPath then
      _SP.Logger.LogWarn("[GMMedia] \230\151\160\230\179\149\232\167\163\230\158\144\232\167\134\233\162\145\232\183\175\229\190\132: " .. tostring(InputPath))
      return false
    end
    local bLooping = IsTrue(type(Param1) == "table" and Param1[2] or nil)
    ReleasePlayback(self, true)
    local MediaSystem = UE.USPMediaSystem.Get(_SP.OwningGameInstance)
    local UIManager = GetUIManager()
    if not (MediaSystem and MediaSystem:IsValid()) or not UIManager then
      _SP.Logger.LogWarn("[GMMedia] MediaSystem \230\136\150 UIManager \228\184\141\229\143\175\231\148\168")
      return false
    end
    local Source = MediaSystem:AcquireSource(ResolvedPath)
    if not Source or not Source:IsHandleValid() then
      _SP.Logger.LogWarn("[GMMedia] AcquireSource \229\164\177\232\180\165: " .. tostring(ResolvedPath))
      return false
    end
    local Player = MediaSystem:CreatePlayerForSource(Source)
    if not Player or not Player:IsHandleValid() then
      ReleaseHandle(Source)
      _SP.Logger.LogWarn("[GMMedia] CreatePlayerForSource \229\164\177\232\180\165: " .. tostring(ResolvedPath))
      return false
    end
    local MaterialPath = ResourceConfig.VersionUpdateRes.MatUpdateLoopPath
    local bCreated, Material, Texture = UE.USPMediaPlaybackLibrary.CreateMaterialAndTextureForSourcePath(_SP.OwningGameInstance, MaterialPath, ResolvedPath, "TargetTexture")
    if not (bCreated and Material and Texture) or not Texture:IsHandleValid() then
      ReleaseHandle(Player)
      ReleaseHandle(Source)
      ReleaseHandle(Texture)
      _SP.Logger.LogWarn("[GMMedia] \229\136\155\229\187\186\232\167\134\233\162\145\230\157\144\232\180\168\230\136\150\231\186\185\231\144\134\229\164\177\232\180\165: " .. tostring(ResolvedPath))
      return false
    end
    Texture:SetAutoClear(false)
    if not Texture:BindToPlayer(Player) then
      ReleaseHandle(Player)
      ReleaseHandle(Source)
      ReleaseHandle(Texture)
      _SP.Logger.LogWarn("[GMMedia] BindToPlayer \229\164\177\232\180\165: " .. tostring(ResolvedPath))
      return false
    end
    self.GMMediaPlayer = Player
    self.GMMediaSource = Source
    self.GMMediaTexture = Texture
    self.GMMediaMaterial = Material
    self.GMMediaUIManager = UIManager
    self.GMMediaResolvedPath = ResolvedPath
    UIManager:ShowMovieMaterialToBottom(Material, 2560, 1080, false)
    Player:SetLooping(bLooping)
    if not Player:OpenSource(Source, true) then
      _SP.Logger.LogWarn("[GMMedia] OpenSource \229\164\177\232\180\165: " .. tostring(ResolvedPath))
      ReleasePlayback(self, true)
      return false
    end
    _SP.Logger.Log(string.format("[GMMedia] \229\188\128\229\167\139\230\146\173\230\148\190 Path=%s Loop=%s", tostring(ResolvedPath), tostring(bLooping)))
    return true
  end
  
  function GMSystem:GMMedia_PlayTenPullSequence(Param1, Param2)
    local HighestRare = math.floor(tonumber(type(Param1) == "table" and Param1[1] or nil) or 5)
    if 3 ~= HighestRare and 4 ~= HighestRare and 5 ~= HighestRare then
      local Reason = "\230\156\128\233\171\152\231\168\128\230\156\137\229\186\166\228\187\133\230\148\175\230\140\129 3\227\128\1294\227\128\1295\239\188\140\229\189\147\229\137\141\229\128\188\239\188\154" .. tostring(HighestRare)
      ShowToast("\230\168\161\230\139\159\229\141\129\232\191\158\228\184\137\230\174\181\232\167\134\233\162\145\229\164\177\232\180\165\239\188\154" .. Reason)
      _SP.Logger.LogWarn("[GMMedia] %s", Reason)
      return false
    end
    local Paths, FailedReason = GetTenPullCeremonyPaths(HighestRare)
    if not Paths then
      ShowToast("\230\168\161\230\139\159\229\141\129\232\191\158\228\184\137\230\174\181\232\167\134\233\162\145\229\164\177\232\180\165\239\188\154" .. tostring(FailedReason))
      _SP.Logger.LogWarn("[GMMedia] %s", tostring(FailedReason))
      return false
    end
    ReleasePlayback(self, true)
    local MediaSystem = UE.USPMediaSystem.Get(_SP.OwningGameInstance)
    local UIManager = GetUIManager()
    if not MediaSystem or not MediaSystem:IsValid() then
      FailedReason = "MediaSystem \228\184\141\229\143\175\231\148\168"
    elseif not UIManager then
      FailedReason = "UIManager \228\184\141\229\143\175\231\148\168"
    end
    if FailedReason then
      ShowToast("\230\168\161\230\139\159\229\141\129\232\191\158\228\184\137\230\174\181\232\167\134\233\162\145\229\164\177\232\180\165\239\188\154" .. FailedReason)
      _SP.Logger.LogWarn("[GMMedia] %s", FailedReason)
      return false
    end
    self.GMMediaSequenceSlots = {}
    self.GMMediaSequenceUIManager = UIManager
    self.GMMediaSequenceCurrentIndex = 1
    self.bGMMediaSequenceRunning = true
    for Index = 1, 3 do
      local Slot
      Slot, FailedReason = CreateSequenceSlot(self, MediaSystem, UIManager, Paths[Index], Index)
      if not Slot then
        ShowToast("\230\168\161\230\139\159\229\141\129\232\191\158\228\184\137\230\174\181\232\167\134\233\162\145\229\164\177\232\180\165\239\188\154" .. tostring(FailedReason))
        _SP.Logger.LogWarn("[GMMedia] %s", tostring(FailedReason))
        ReleasePlayback(self, true)
        return false
      end
      self.GMMediaSequenceSlots[Index] = Slot
    end
    if not OpenSequenceSlot(self.GMMediaSequenceSlots[1]) or not OpenSequenceSlot(self.GMMediaSequenceSlots[2]) then
      FailedReason = "\230\137\147\229\188\128\231\172\172\228\184\128\230\174\181\230\136\150\233\162\132\231\131\173\231\172\172\228\186\140\230\174\181\229\164\177\232\180\165"
      ShowToast("\230\168\161\230\139\159\229\141\129\232\191\158\228\184\137\230\174\181\232\167\134\233\162\145\229\164\177\232\180\165\239\188\154" .. FailedReason)
      _SP.Logger.LogWarn("[GMMedia] %s", FailedReason)
      ReleasePlayback(self, true)
      return false
    end
    _SP.Logger.Log(string.format("[GMMedia] \229\188\128\229\167\139\230\168\161\230\139\159\229\141\129\232\191\158\228\184\137\230\174\181\232\167\134\233\162\145 Rare=%d Paths={%s, %s, %s}", HighestRare, tostring(Paths[1]), tostring(Paths[2]), tostring(Paths[3])))
    return true
  end
  
  function GMSystem:SimulateTenPullGachaCeremony(Param1, Param2)
    return self:GMMedia_PlayTenPullSequence(Param1, Param2)
  end
  
  function GMSystem:GMMedia_OnSequencePlayerOpened(DelegateID, SlotIndex)
    if not self.bGMMediaSequenceRunning then
      return
    end
    local Slot = self.GMMediaSequenceSlots and self.GMMediaSequenceSlots[SlotIndex]
    if not Slot then
      return
    end
    Slot.bOpened = true
    _SP.Logger.Log(string.format("[GMMedia] \229\141\129\232\191\158\232\167\134\233\162\145\231\172\172%d\230\174\181\229\183\178\230\137\147\229\188\128 Path=%s", Slot.Index, tostring(Slot.Path)))
    if (Slot.Index == self.GMMediaSequenceCurrentIndex or Slot.bPlayWhenOpened) and not StartSequenceSlot(self, Slot) then
      local Reason = string.format("\231\172\172%d\230\174\181\229\188\128\229\167\139\230\146\173\230\148\190\229\164\177\232\180\165", Slot.Index)
      ShowToast("\230\168\161\230\139\159\229\141\129\232\191\158\228\184\137\230\174\181\232\167\134\233\162\145\229\164\177\232\180\165\239\188\154" .. Reason)
      _SP.Logger.LogWarn("[GMMedia] %s", Reason)
      ReleasePlayback(self, true)
    end
  end
  
  function GMSystem:GMMedia_OnSequencePlayerEnded(DelegateID, SlotIndex)
    if not self.bGMMediaSequenceRunning then
      return
    end
    local Slot = self.GMMediaSequenceSlots and self.GMMediaSequenceSlots[SlotIndex]
    if not Slot or Slot.Index ~= self.GMMediaSequenceCurrentIndex then
      return
    end
    _SP.Logger.Log("[GMMedia] \229\141\129\232\191\158\232\167\134\233\162\145\231\172\172" .. tostring(Slot.Index) .. "\230\174\181\230\146\173\230\148\190\231\187\147\230\157\159")
    Slot.Player:Close()
    local NextIndex = Slot.Index + 1
    if NextIndex > 3 then
      ReleasePlayback(self, true)
      _SP.Logger.Log("[GMMedia] \229\141\129\232\191\158\228\184\137\230\174\181\232\167\134\233\162\145\230\146\173\230\148\190\229\174\140\230\136\144")
      return
    end
    self.GMMediaSequenceCurrentIndex = NextIndex
    local NextSlot = self.GMMediaSequenceSlots[NextIndex]
    if not StartSequenceSlot(self, NextSlot) then
      local Reason = string.format("\231\172\172%d\230\174\181\229\188\128\229\167\139\230\146\173\230\148\190\229\164\177\232\180\165", NextIndex)
      ShowToast("\230\168\161\230\139\159\229\141\129\232\191\158\228\184\137\230\174\181\232\167\134\233\162\145\229\164\177\232\180\165\239\188\154" .. Reason)
      _SP.Logger.LogWarn("[GMMedia] %s", Reason)
      ReleasePlayback(self, true)
    end
  end
  
  function GMSystem:GMMedia_StopPlayback(Param1, Param2)
    local PreviousPath = self.GMMediaResolvedPath
    ReleasePlayback(self, true)
    _SP.Logger.Log("[GMMedia] \229\183\178\229\129\156\230\173\162\229\185\182\233\135\138\230\148\190 Path=" .. tostring(PreviousPath))
  end
  
  function GMSystem:GMMedia_DumpPlaybackState(Param1, Param2)
    local Player = self.GMMediaPlayer
    local SequenceSlot = self.GMMediaSequenceSlots and self.GMMediaSequenceSlots[self.GMMediaSequenceCurrentIndex]
    _SP.Logger.Log(string.format("[GMMedia] Path=%s PlayerValid=%s IsPlaying=%s SequenceRunning=%s SequenceIndex=%s SequencePath=%s", tostring(self.GMMediaResolvedPath), tostring(nil ~= Player and Player:IsHandleValid()), tostring(nil ~= Player and Player:IsHandleValid() and Player:IsPlaying()), tostring(self.bGMMediaSequenceRunning == true), tostring(self.GMMediaSequenceCurrentIndex), tostring(SequenceSlot and SequenceSlot.Path)))
  end
  
  function GMSystem:GMMedia_ReleasePlayback()
    ReleasePlayback(self, true)
  end
end
