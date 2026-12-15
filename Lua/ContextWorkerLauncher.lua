local Launcher = {}

local function boundedError(value)
  return tostring(value or "unknown error"):gsub("[%c]", " "):sub(1, 256)
end

local function jsonString(value)
  return "\"" .. value:gsub("[%z\001-\031\\\"]", function(character)
    if "\"" == character then
      return "\\\""
    end
    if "\\" == character then
      return "\\\\"
    end
    return string.format("\\u%04x", character:byte())
  end) .. "\""
end

local function jsonArray(values)
  local output = {}
  for index, value in ipairs(values) do
    output[index] = jsonString(value)
  end
  return "[" .. table.concat(output, ",") .. "]"
end

local function isWindows(ue)
  local platform
  if ue then
    local ok, value = pcall(function()
      return ue.UGameplayStatics.GetPlatformName()
    end)
    if ok then
      platform = value
    end
  end
  if nil ~= platform then
    if type(platform) ~= "string" then
      return false
    end
    platform = platform:lower()
    return "windows" == platform or "win64" == platform or "win32" == platform
  end
  return package and "string" == type(package.config) and package.config:sub(1, 1) == "\\"
end

local function validPath(path, extension)
  if type(path) ~= "string" or "" == path or path:find("[%z\001-\031\127]") then
    return false
  end
  if not path:match("^[A-Za-z]:[\\/]") then
    return false
  end
  if nil ~= extension and path:sub(-#extension):lower() ~= extension then
    return false
  end
  return nil ~= utf8.len(path)
end

local function pythonBridge(ue)
  if not ue then
    return nil, "UE Python bridge unavailable; context preparation requires the editor"
  end
  local ok, library, reason = pcall(function()
    local python = ue.UPythonScriptLibrary
    if not python or type(python.IsPythonAvailable) ~= "function" then
      return nil, "PythonScriptPlugin bridge unavailable in this editor"
    end
    if python.IsPythonAvailable() ~= true then
      return nil, "UE Python support is disabled or unavailable in this build"
    end
    if "function" ~= type(python.ExecutePythonCommand) then
      return nil, "UE Python ExecutePythonCommand is unavailable"
    end
    return python
  end)
  if not ok then
    return nil, "UE Python availability check failed: " .. boundedError(library)
  end
  return library, reason
end

local function launch(scriptPath, requestPath, projectRoot, requestArgument)
  local ue = rawget(_G, "UE")
  if not isWindows(ue) then
    return false, "context worker launch requires Windows"
  end
  if not (validPath(scriptPath, ".ps1") and validPath(requestPath, ".json")) or not validPath(projectRoot) then
    return false, "worker script, request and ProjectRoot must be absolute Windows UTF-8 paths without control characters"
  end
  local python, reason = pythonBridge(ue)
  if not python then
    return false, reason
  end
  local worker_ok, worker_exists = pcall(function()
    return ue.UBlueprintPathsLibrary.FileExists(scriptPath)
  end)
  if not worker_ok then
    return false, "cannot check context worker file: " .. scriptPath .. ": " .. boundedError(worker_exists)
  end
  if true ~= worker_exists then
    return false, "context worker file is missing: " .. scriptPath
  end
  local arguments = {
    "-NoProfile",
    "-NonInteractive",
    "-ExecutionPolicy",
    "Bypass",
    "-File",
    scriptPath,
    requestArgument,
    requestPath,
    "-ProjectRoot",
    projectRoot
  }
  local encodedArguments = jsonArray(arguments)
  if #encodedArguments > 30000 then
    return false, "worker arguments exceed Windows command length"
  end
  local code = "import os, shutil, subprocess\n" .. "_hs_worker_pwsh = os.path.join(os.environ.get('ProgramFiles', 'C:/Program Files'), 'PowerShell', '7', 'pwsh.exe')\n" .. "_hs_worker_exe = shutil.which('pwsh.exe') or (_hs_worker_pwsh if os.path.isfile(_hs_worker_pwsh) else None) or shutil.which('powershell.exe')\n" .. [[
if not _hs_worker_exe:
    raise RuntimeError('PowerShell 7 or Windows PowerShell executable is unavailable')
]] .. "subprocess.Popen([_hs_worker_exe] + " .. encodedArguments .. ", creationflags=0x08000000, shell=False, close_fds=True, stdin=subprocess.DEVNULL, " .. "stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)"
  local ok, launched = pcall(python.ExecutePythonCommand, code)
  if ok and true == launched then
    return true
  end
  return false, "Python worker launch failed: " .. boundedError(ok and "execution rejected; inspect UE Output Log" or launched)
end

function Launcher.Launch(scriptPath, requestPath, projectRoot)
  return launch(scriptPath, requestPath, projectRoot, "-AutoRequestFile")
end

function Launcher.LaunchReplay(scriptPath, requestPath, projectRoot)
  return launch(scriptPath, requestPath, projectRoot, "-RequestPath")
end

return Launcher
