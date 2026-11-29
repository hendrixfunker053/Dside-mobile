package funkin.backend;

import animate.FlxAnimateAssets;
using StringTools;

#if (MODS_ALLOWED || ASSET_REDIRECT)
import sys.FileSystem;
#end

/**
 * Connects flixel-animate's asset reader to NightmareVision's asset backend.
 *
 * Supports dynamic mod files on mobile through FunkinAssets,
 * allowing atlas JSON and spritemap images to use the same backend.
 */
class FlxAnimateAssetBridge
{
    static var installed:Bool = false;

    public static function install():Void
    {
        if (installed) return;
        installed = true;

        FlxAnimateAssets.exists = existsAsset;
        FlxAnimateAssets.getText = getText;
        FlxAnimateAssets.getBytes = getBytes;
        FlxAnimateAssets.getBitmapData = getBitmapData;
        FlxAnimateAssets.list = listAssets;
    }

    /**
     * Explicitly preserves the AssetType expected by flixel-animate.
     */
    static function existsAsset(
        path:String,
        type:animate.FlxAnimateAssets.AssetType
    ):Bool
    {
        return FunkinAssets.exists(path, cast type);
    }

    static function getText(path:String):String
    {
        var content = FunkinAssets.getContent(path);

        // Normalize incomplete BetterTextureAtlas metadata.
        if (path.endsWith("/Animation.json") || path == "Animation.json")
        {
            try
            {
                var data:Dynamic = haxe.Json.parse(content);

                if (data != null)
                {
                    var md:Dynamic = Reflect.field(data, "MD");

                    if (md == null)
                    {
                        md = {};
                        Reflect.setField(data, "MD", md);
                    }

                    if (Reflect.field(md, "FRT") == null)
                        Reflect.setField(md, "FRT", 24);

                    if (Reflect.field(md, "W") == null)
                        Reflect.setField(md, "W", 1280);

                    if (Reflect.field(md, "H") == null)
                        Reflect.setField(md, "H", 720);

                    if (Reflect.field(md, "BGC") == null)
                        Reflect.setField(md, "BGC", "#FFFFFF");

                    content = haxe.Json.stringify(data);
                }
            }
            catch (e:Dynamic)
            {
                trace('Could not normalize Animate atlas metadata: $path ($e)');
            }
        }

        return content;
    }

    static function getBytes(path:String):haxe.io.Bytes
    {
        return FunkinAssets.getBytes(path);
    }

    static function getBitmapData(path:String):openfl.display.BitmapData
    {
        return cast FunkinAssets.getBitmapData(path);
    }

    /**
     * Matches FlxAnimateAssets.list's original optional parameter signature.
     */
    static function listAssets(
        path:String,
        ?type:animate.FlxAnimateAssets.AssetType,
        ?library:String,
        includeSubDirectories:Bool = false
    ):Array<String>
    {
        return listFiles(path, includeSubDirectories);
    }

    static function listFiles(
        path:String,
        includeSubDirectories:Bool
    ):Array<String>
    {
        #if (MODS_ALLOWED || ASSET_REDIRECT)
        if (FileSystem.exists(path) && FileSystem.isDirectory(path))
        {
            var result:Array<String> = [];
            collectFiles(path, path, includeSubDirectories, result);
            return result;
        }
        #end

        var prefix = path;

        if (!prefix.endsWith("/"))
            prefix += "/";

        return openfl.utils.Assets.list().filter((asset:String) ->
        {
            if (!asset.startsWith(prefix))
                return false;

            var relative = asset.substr(prefix.length);

            return includeSubDirectories || !relative.contains("/");
        }).map((asset:String) -> asset.substr(prefix.length));
    }

    #if (MODS_ALLOWED || ASSET_REDIRECT)
    static function collectFiles(
        directory:String,
        root:String,
        recursive:Bool,
        output:Array<String>
    ):Void
    {
        for (entry in FileSystem.readDirectory(directory))
        {
            var fullPath = directory + "/" + entry;

            if (FileSystem.isDirectory(fullPath))
            {
                if (recursive)
                    collectFiles(fullPath, root, recursive, output);
            }
            else
            {
                output.push(fullPath.substr(root.length + 1));
            }
        }
    }
    #end
}
