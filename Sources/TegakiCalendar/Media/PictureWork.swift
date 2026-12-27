import Foundation

// 1.7 (docs/R1_7_CONTRACT.md §3.10, §3.19): the one way the blocking work on pictures (ImageIO, CoreGraphics, PDFKit) leaves the
// main thread. Never in a task: a task runs on a thread of Swift's own pool, which has as many as the device has cores and gets
// no more while they wait. ImageIO's HEIC decoder holds the thread that called it until other threads have made its tiles. With
// as many photos at once as cores, every thread of the pool waited for tiles that no thread was left to make: no picture ever
// came, and no other task of the app ran any more (measured: 8 photos on 8 cores).

/// The queue of the app's blocking work on pictures.
enum PictureWork {
    /// How many pieces of work run at a time: a PDF's page that takes seconds does not keep the paper's photos waiting, and few
    /// pictures are unpacked in memory at once.
    static let width = 2

    private static let queue: OperationQueue = {
        let queue = OperationQueue()
        queue.name = "com.syfan0.tegakicalendar.picture-work"
        queue.maxConcurrentOperationCount = OperationQueue.defaultMaxConcurrentOperationCount // MUTATION RI-87
        queue.qualityOfService = .userInitiated
        return queue
    }()

    /// Runs `work` on the queue and gives back what it gave. The work asked first starts first (`isolation`: it is put on the
    /// queue where the caller runs, without a thread of the pool in between). It is not stopped when nobody waits any more.
    static func run<T: Sendable, E: Error>(isolation: isolated (any Actor)? = #isolation,
                                           _ work: @escaping @Sendable () throws(E) -> T) async throws(E) -> T {
        let result: Result<T, E> = await withCheckedContinuation { waiting in
            queue.addOperation {
                waiting.resume(returning: autoreleasepool { Result(catching: work) })
            }
        }
        return try result.get()
    }
}
