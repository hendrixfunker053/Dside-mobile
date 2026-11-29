
package funkin.backend;

import animate.FlxAnimateAssets;
import animate.FlxAnimateAssets.AssetType;

import funkin.FunkinAssets;

import haxe.io.Bytes;
import openfl.Assets;
import openfl.display.BitmapData;

using StringTools;

#if (MODS_ALLOWED || ASSET_REDIRECT)
import sys.FileSystem;
#end

class FlxAnimateAssetBridge
{
    static var installed:Bool = false;

    public static function install():Void
    {
        if (installed) return;
        installed = true;

        FlxAnimateAssets.exists = existsAsset;
        FlxAnimateAssets.getText = getTextAsset;
        FlxAnimateAssets.getBytes = getBytesAsset;
        FlxAnimateAssets.getBitmapData = getBitmapDataAsset;
        FlxAnimateAssets.list = listAssets;
    }

    /**
     * Checks whether an asset exists.
     */
    static function existsAsset(path:String, type:AssetType):Bool
    {
        return FunkinAssets.exists(path, cast type);
    }

    /**
     * Retrieves text from the game's asset system.
     */
    static function getTextAsset(path:String):String
    {
        var content:String = FunkinAssets.getContent(path);

        // A UTF-8 BOM at the start makes haxe.Json.parse fail, so drop it
        // (some Adobe Animate exports of spritemapN.json / Animation.json include one).
        if (content.length > 0 && content.charCodeAt(0) == 0xFEFF)
            content = content.substr(1);

        // Keep Animation.json content compatible with FlxAnimate.
        if (path.toLowerCase().endsWith("animation.json"))
        {
            content = content.replace("\r\n", "\n");
        }

        return content;
    }

    /**
     * Retrieves bytes from the game's asset system.
     */
    static function getBytesAsset(path:String):Bytes
    {
        return FunkinAssets.getBytes(path);
    }

    /**
     * Retrieves bitmap data from the game's asset system.
     */
    static function getBitmapDataAsset(path:String):BitmapData
    {
        return cast FunkinAssets.getBitmapData(path);
    }

    /**
     * Lists files from mods or packaged assets.
     *
     * Keep the optional parameters identical to FlxAnimateAssets.list.
     */
    static function listAssets(
        path:String,
        ?type:AssetType,
        ?library:String,
        includeSubDirectories:Bool = false
    ):Array<String>
    {
        var result:Array<String> = [];

        var prefix:String = path;
        if (!prefix.endsWith("/")) prefix += "/";

        #if (MODS_ALLOWED || ASSET_REDIRECT)
        var root:String = path;
        while (root.length > 1 && root.endsWith("/"))
            root = root.substr(0, root.length - 1);

        if (FileSystem.exists(root) && FileSystem.isDirectory(root))
        {
            // flixel-animate filters these names with `startsWith("spritemap")`, so they have to be
            // relative to `path` (like FileSystem.readDirectory), NOT full paths.
            collectFiles(root, "", result, includeSubDirectories);
            return result;
        }
        #end

        for (asset in Assets.list())
        {
            if (!asset.startsWith(prefix)) continue;

            var relative:String = asset.substr(prefix.length);

            if (relative.length == 0) continue;

            if (!includeSubDirectories && relative.contains("/"))
                continue;

            if (!result.contains(relative))
                result.push(relative);
        }

        return result;
    }

    #if (MODS_ALLOWED || ASSET_REDIRECT)
    /**
     * Recursively collects files from a filesystem directory.
     *
     * Entries are stored relative to `root` (e.g. `spritemap1.json`, or `sub/file.json` when recursive).
     */
    static function collectFiles(
        root:String,
        relativeDir:String,
        output:Array<String>,
        recursive:Bool
    ):Void
    {
        var current:String = relativeDir.length == 0 ? root : root + "/" + relativeDir;

        if (!FileSystem.exists(current) || !FileSystem.isDirectory(current))
            return;

        for (entry in FileSystem.readDirectory(current))
        {
            var relative:String = relativeDir.length == 0 ? entry : relativeDir + "/" + entry;
            var fullPath:String = root + "/" + relative;

            if (FileSystem.isDirectory(fullPath))
            {
                if (recursive)
                    collectFiles(root, relative, output, true);
            }
            else if (!output.contains(relative))
            {
                output.push(relative);
            }
        }
    }
    #end
}
