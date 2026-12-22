class Target < ISM::Software

    module Default
        Libepoxy = "Libepoxy"
        LibepoxyEnabled = "true"
        LibepoxyDisabled = "false"
        LibXdmcp = "LibXdmcp"
        LibXdmcpEnabled = "true"
        LibXdmcpDisabled = "false"
        Libtirpc = "Libtirpc"
        LibtirpcEnabled = "true"
        LibtirpcDisabled = "false"
        Mesa = "Mesa"
        GlxEnabled = "-Dglx=true"
        GlxDisabled = "-Dglx=false"
    end

    def prepare
        @buildDirectory = true
        super
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def configure
        super

        libepoxyMode = Default::LibepoxyDisabled

        if option(name: Default::Libepoxy)
            libepoxyMode = Default::LibepoxyEnabled
        end

        libXdmcpMode = Default::LibXdmcpDisabled

        if option(name: Default::LibXdmcp)
            libXdmcpMode = Default::LibXdmcpEnabled
        end

        libtirpcMode = Default::LibtirpcDisabled

        if option(name: Default::Libtirpc)
            libtirpcMode = Default::LibtirpcEnabled
        end

        glxMode = Default::GlxDisabled

        if option(name: Default::Mesa)
            glxMode = Default::GlxEnabled
        end

        runMesonCommand(arguments:  "setup                                                  \
                                    --reconfigure                                           \
                                    #{@buildDirectoryNames["MainBuild"]}                    \
                                    --prefix=/usr                                           \
                                    --localstatedir=/var                                    \
                                    -Dsuid_wrapper=true                                     \
                                    -Dglamor=#{libepoxyMode}                                \
                                    #{glxMode}                                              \
                                    -Dxdmcp=#{libXdmcpMode}                                 \
                                    -Dsecure-rpc=#{libtirpcMode}                            \
                                    -Dxkb_output_dir=/var/lib/xkb",
                        path:       sourcePath)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def build
        super

        runNinjaCommand(path: buildPath)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def prepareInstallation
        super

        runNinjaCommand(arguments:      "install",
                        path:           buildPath,
                        environment:    {"DESTDIR" => "#{stagedPath}"})

        createDirectory(path: "#{stagedPath}etc/X11/xorg.conf.d")
        createDirectory(path: "#{stagedPath}etc/sysconfig")

        if pathExists?(path: "/etc/sysconfig/createfiles", type: :target)
            copyFile(   path: "/etc/sysconfig/createfiles",
                        targetPath: "#{stagedPath}etc/sysconfig/createfiles")
        else
            createFile(path: "#{stagedPath}etc/sysconfig/createfiles")
        end

        createFilesData = <<-CODE
        /tmp/.ICE-unix dir 1777 root root
        /tmp/.X11-unix dir 1777 root root
        CODE
        addMissingFileContent(path: "#{stagedPath}etc/sysconfig/createfiles",data: createFilesData)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

end
