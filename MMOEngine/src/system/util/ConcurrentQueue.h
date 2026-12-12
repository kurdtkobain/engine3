/*
** Copyright (C) 2007-2019 SWGEmu
** See file COPYING for copying conditions.
*/

#ifndef CONCURRENTQUEUE_H_
#define CONCURRENTQUEUE_H_

#include "system/platform.h"

#include <atomic>

/*
 * A small MPMC queue facade used by the packet and task buffers.
 *
 * By default it wraps boost::lockfree::queue. Configure with
 * -DUSE_MOODYCAMEL_QUEUE=ON to use the vendored moodycamel::ConcurrentQueue
 * instead (see system/util/moodycamel/concurrentqueue.h), which removes the
 * Boost.Lockfree dependency.
 */
#ifdef E3_USE_MOODYCAMEL_QUEUE
	#include "system/util/moodycamel/concurrentqueue.h"

	namespace sys {
	  namespace util {

		template<typename T>
		class ConcurrentQueue {
			moodycamel::ConcurrentQueue<T> queue;

		public:
			ConcurrentQueue() : queue() {
			}

			explicit ConcurrentQueue(size_t capacity) : queue(capacity) {
			}

			bool push(const T& value) {
				return queue.enqueue(value);
			}

			bool pop(T& value) {
				return queue.try_dequeue(value);
			}

			bool empty() {
				return queue.size_approx() == 0;
			}

			bool is_lock_free() {
				// moodycamel uses atomics internally; report whether the
				// platform's atomics are lock free as a sanity check.
				static std::atomic<size_t> probe;

				return probe.is_lock_free();
			}
		};

	  } // namespace util
	} // namespace sys
#else
	#include <boost/lockfree/queue.hpp>

	namespace sys {
	  namespace util {

		template<typename T>
		class ConcurrentQueue {
			boost::lockfree::queue<T, boost::lockfree::fixed_sized<false>> queue;

		public:
			ConcurrentQueue() : queue() {
			}

			explicit ConcurrentQueue(size_t capacity) : queue(capacity) {
			}

			bool push(const T& value) {
				return queue.push(value);
			}

			bool pop(T& value) {
				return queue.pop(value);
			}

			bool empty() {
				return queue.empty();
			}

			bool is_lock_free() {
				return queue.is_lock_free();
			}
		};

	  } // namespace util
	} // namespace sys
#endif

#endif /* CONCURRENTQUEUE_H_ */
