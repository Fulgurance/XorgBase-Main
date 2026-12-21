class Target < ISM::Software

    module Default
        Libtirpc = "Libtirpc"
        LibtirpcEnabled = "true"
        LibtirpcDisabled = "false"
        Mesa = "Mesa"
        GlxEnabled = "-Dglx=true"
        GlxDisabled = "-Dglx=false"
        Feature = "Libepoxy"
        Enabled = "-Dglamor=true"
        Disabled = "-Dglamor=false"
    end

    def prepare
        @buildDirectory = true
        super
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def configure
        super

        libtirpcMode = Default::LibtirpcDisabled

        if option(Default::Libtirpc)
            libtirpcMode = Default::LibtirpcEnabled
        end

        glxMode = Default::GlxDisabled

        if option(Default::Mesa)
            glxMode = Default::GlxEnabled
        end

        platformOptions = Default::Disabled

        if option(Default::Feature)
            platformOptions = Default::Enabled
        end

        runMesonCommand(arguments:  "setup                                  \
                                    --reconfigure                           \
                                    #{@buildDirectoryNames["MainBuild"]}    \
                                    --prefix=/usr                           \
                                    #{platformOptions}                      \
                                    --buildtype=release                     \
                                    -Dxkb_output_dir=/var/lib/xkb           \
                                    #{glxMode}                              \
                                    -Dxdmcp=false                           \
                                    -Dsecure-rpc=#{libtirpcMode}",
                        path:       mainWorkDirectoryPath)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def build
        super

        runNinjaCommand(path: buildDirectoryPath)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def prepareInstallation
        super

        runNinjaCommand(arguments:      "install",
                        path:           buildDirectoryPath,
                        environment:    {"DESTDIR" => "#{builtSoftwareDirectoryPath}#{rootPath}"})

        makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}etc/sysconfig")

        createFilesData = <<-CODE
        /tmp/.X11-unix dir 1777 root root
        CODE
        fileWriteData("#{builtSoftwareDirectoryPath}#{rootPath}etc/sysconfig/createfiles",createFilesData)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

end
