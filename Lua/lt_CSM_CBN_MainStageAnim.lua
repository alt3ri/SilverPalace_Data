local M = {}
local FALLBACK_PAD_SECONDS = 0.05
local FALLBACK_DEFAULT_SECONDS = 1
local FALLBACK_POLL_SECONDS = 0.2
local FALLBACK_MAX_POLLS = 50
M._TokenByOwner = setmetatable({}, {__mode = "k"})
M._TimerByOwner = setmetatable({}, {__mode = "k"})

function M._BuildKey(caseRoot, animInName)
  local rootName = caseRoot and caseRoot.GetName and caseRoot:GetName() or "nil"
  return string.format("%s|%s", tostring(rootName), tostring(animInName))
end

function M._GetToken(owner, key)
  local tokens = M._TokenByOwner[owner]
  return tokens and tokens[key] or nil
end

function M._ClearToken(owner, key)
  local tokens = M._TokenByOwner[owner]
  if tokens then
    tokens[key] = nil
  end
end

function M._NextToken(owner, key)
  local tokens = M._TokenByOwner[owner]
  if nil == tokens then
    tokens = {}
    M._TokenByOwner[owner] = tokens
  end
  local token = (tokens[key] or 0) + 1
  tokens[key] = token
  return token
end

function M._StopTimer(owner, key)
  local timers = M._TimerByOwner[owner]
  local handle = timers and timers[key] or nil
  if nil == handle then
    return
  end
  timers[key] = nil
  local ViewModel = owner and owner.ViewModel
  if ViewModel and ViewModel.ClearTimer then
    ViewModel:ClearTimer(handle)
  end
end

function M._SetTimerHandle(owner, key, handle)
  local timers = M._TimerByOwner[owner]
  if nil == timers then
    timers = {}
    M._TimerByOwner[owner] = timers
  end
  timers[key] = handle
end

function M._IsWidgetAlive(caseRoot)
  if nil == caseRoot then
    return false
  end
  if nil == caseRoot.IsValid then
    return true
  end
  return caseRoot:IsValid() == true
end

function M._IsAnimationPlaying(caseRoot, anim)
  if nil == caseRoot or nil == anim or nil == caseRoot.IsAnimationPlaying then
    return false
  end
  return caseRoot:IsAnimationPlaying(anim) == true
end

function M._ResolveFallbackSeconds(animIn)
  local seconds = animIn and animIn.GetEndTime and tonumber(animIn:GetEndTime()) or nil
  if nil == seconds or seconds <= 0 then
    return FALLBACK_DEFAULT_SECONDS
  end
  return seconds + FALLBACK_PAD_SECONDS
end

function M._PlayLoop(caseRoot, animLoopName, logTag, canPlayLoop)
  if not M._IsWidgetAlive(caseRoot) then
    return
  end
  if nil ~= canPlayLoop and false == canPlayLoop() then
    return
  end
  if nil == caseRoot[animLoopName] then
    _SP.Logger.LogFormat("[CBN_MainStageAnim] \229\163\179=%s \230\156\170\232\181\183\230\146\173 Loop\239\188\154Loop \229\173\151\230\174\181\228\184\186\231\169\186 Root=%s Loop=%s", logTag, tostring(caseRoot:GetName()), tostring(animLoopName))
    return
  end
  caseRoot:PlayAnimation(caseRoot[animLoopName], 0, 0)
end

function M._ArmFallbackTimer(owner, caseRoot, animInName, animLoopName, logTag, key, token, seconds, pollCount, canPlayLoop)
  local ViewModel = owner and owner.ViewModel
  if nil == ViewModel or nil == ViewModel.StartTimer_Callback then
    return
  end
  M._StopTimer(owner, key)
  local timerHandle = ViewModel:StartTimer_Callback(seconds, owner, M._OnFallbackTimeout, {
    caseRoot,
    animInName,
    animLoopName,
    logTag,
    key,
    token,
    pollCount or 0,
    canPlayLoop
  })
  M._SetTimerHandle(owner, key, timerHandle)
end

function M._OnFallbackTimeout(owner, caseRoot, animInName, animLoopName, logTag, key, token, pollCount, canPlayLoop)
  if M._GetToken(owner, key) ~= token then
    return
  end
  local timers = M._TimerByOwner[owner]
  if nil == timers then
    return
  end
  timers[key] = nil
  if not M._IsWidgetAlive(caseRoot) then
    M._ClearToken(owner, key)
    return
  end
  local animIn = caseRoot[animInName]
  if M._IsAnimationPlaying(caseRoot, animIn) and pollCount < FALLBACK_MAX_POLLS then
    M._ArmFallbackTimer(owner, caseRoot, animInName, animLoopName, logTag, key, token, FALLBACK_POLL_SECONDS, pollCount + 1, canPlayLoop)
    return
  end
  M._ClearToken(owner, key)
  if animIn then
    caseRoot:UnbindAllFromAnimationFinished(animIn)
  end
  _SP.Logger.LogFormat("[CBN_MainStageAnim] \229\163\179=%s In \231\187\147\230\157\159\229\155\158\232\176\131\230\156\170\229\136\176\239\188\140\229\174\154\230\151\182\229\153\168\232\161\165\230\146\173 Loop Root=%s Loop=%s", logTag, tostring(caseRoot:GetName()), tostring(animLoopName))
  M._PlayLoop(caseRoot, animLoopName, logTag, canPlayLoop)
end

function M.Play(owner, caseRoot, animInName, animLoopName, logTag, canPlayLoop)
  if nil == owner or nil == caseRoot then
    return
  end
  local animIn = caseRoot[animInName]
  if nil == animIn then
    return
  end
  caseRoot:UnbindAllFromAnimationFinished(animIn)
  local key = M._BuildKey(caseRoot, animInName)
  local token = M._NextToken(owner, key)
  M._StopTimer(owner, key)
  caseRoot:BindToAnimationFinished(animIn, function()
    if M._GetToken(owner, key) ~= token then
      return
    end
    M._ClearToken(owner, key)
    M._StopTimer(owner, key)
    M._PlayLoop(caseRoot, animLoopName, logTag, canPlayLoop)
  end)
  M._ArmFallbackTimer(owner, caseRoot, animInName, animLoopName, logTag, key, token, M._ResolveFallbackSeconds(animIn), nil, canPlayLoop)
  caseRoot:PlayAnimation(animIn)
end

function M.StopLoop(owner, caseRoot, animLoopName)
  if nil == owner or nil == caseRoot then
    return
  end
  if not M._IsWidgetAlive(caseRoot) then
    return
  end
  local animLoop = caseRoot[animLoopName]
  if animLoop then
    caseRoot:StopAnimation(animLoop)
  end
end

function M.Clear(owner)
  local timers = M._TimerByOwner[owner]
  M._TokenByOwner[owner] = nil
  if nil == timers then
    M._TimerByOwner[owner] = nil
    return
  end
  M._TimerByOwner[owner] = nil
  local ViewModel = owner and owner.ViewModel
  if nil == ViewModel or nil == ViewModel.ClearTimer then
    return
  end
  for _, handle in pairs(timers) do
    ViewModel:ClearTimer(handle)
  end
end

return M
