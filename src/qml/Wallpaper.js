.pragma library

var shellRoot = "file:///usr/share/bolide-shell/wallpapers/"
var launcherRoot = "file:///usr/share/bolide-launcher/wallpapers/"
var asteroidRoot = "file:///usr/share/asteroid-launcher/wallpapers/"
var solidPrefix = "solid:"

function defaultSource(root) {
    return (root || launcherRoot) + "full/000-flatmesh.jpg"
}

function isSolid(source) {
    return /^solid:#[0-9a-fA-F]{6}$/.test(String(source || ""))
}

function isBundledImage(source, root) {
    var value = canonicalSource(source, root)
    return /\/full\/00[0-2]-(flatmesh|pure-black|pulse-gradient)\.(jpg|qml)$/
        .test(value)
}

function solidColor(source) {
    return isSolid(source) ? String(source).substring(solidPrefix.length) : "#000000"
}

function solidSource(color) {
    return /^#[0-9a-fA-F]{6}$/.test(String(color || ""))
        ? solidPrefix + String(color).toUpperCase()
        : solidPrefix + "#000000"
}

function canonicalSource(source, root) {
    var value = String(source || "")
    if (isSolid(value))
        return value
    if (value.length === 0)
        return defaultSource(root)

    var sourceRoots = [shellRoot, launcherRoot, asteroidRoot]
    var prefix = root || launcherRoot
    for (var i = 0; i < sourceRoots.length; ++i) {
        if (value.indexOf(sourceRoots[i]) === 0)
            return prefix + value.substring(sourceRoots[i].length)
    }
    return value
}

function previewSource(source, root, size) {
    var value = canonicalSource(source, root)
    if (isSolid(value))
        return ""
    var marker = "full/"
    var sourceRoot = value.indexOf(shellRoot) === 0 ? shellRoot
        : value.indexOf(launcherRoot) === 0 ? launcherRoot
        : value.indexOf(asteroidRoot) === 0 ? asteroidRoot : ""
    var markerIndex = sourceRoot.length
    if (markerIndex < 0)
        return ""
    if (sourceRoot.length === 0)
        return value
    var name = value.substring(markerIndex + marker.length)
        .replace(/\.qml$|\.png$|\.jpe?g$|\.svg$/, "")
    return (root || launcherRoot) + size + "/" + name + ".jpg"
}
