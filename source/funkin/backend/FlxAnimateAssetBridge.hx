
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
        if (FileSystem.exists(path) && FileSystem.isDirectory(path))
        {
            collectFiles(path, result, includeSubDirectories);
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
     */
    static function collectFiles(
        directory:String,
        output:Array<String>,
        recursive:Bool
    ):Void
    {
        if (!FileSystem.exists(directory) || !FileSystem.isDirectory(directory))
            return;

        for (entry in FileSystem.readDirectory(directory))
        {
            var fullPath:String = directory + "/" + entry;

            if (FileSystem.isDirectory(fullPath))
            {
                if (recursive)
                    collectFiles(fullPath, output, true);
            }
            else
            {
                if (!output.contains(fullPath))
                    output.push(fullPath);
            }
        }
    }
    #end
}
